import '../../data/models/ai_tool_model.dart';
import '../../data/models/sync/sync_history_model.dart';
import '../api/aitools_api_client.dart';
import '../api/openai_api_client.dart';
import '../api/huggingface_client.dart';
import '../api/rapidapi_client.dart';
import '../scrapers/aitools_scraper.dart';
import '../scrapers/futuretools_scraper.dart';
import '../parsers/github_parser.dart';
import '../parsers/api_response_parser.dart';
import '../parsers/json_parser.dart';
import 'data_merger.dart';
import '../../core/database/database_helper.dart';
import '../../core/constants/app_constants.dart';

enum SyncSource {
  aitoolsApi,
  aitoolsScraper,
  futuretoolsScraper,
  github,
  openai,
  huggingface,
  rapidapi,
}

class SyncService {
  final AIToolsApiClient _aitoolsApi = AIToolsApiClient();
  final AIToolsScraper _aitoolsScraper = AIToolsScraper();
  final FutureToolsScraper _futuretoolsScraper = FutureToolsScraper();
  final GitHubParser _githubParser = GitHubParser();
  final OpenAIApiClient _openaiClient = OpenAIApiClient();
  final HuggingFaceClient _huggingfaceClient = HuggingFaceClient();
  final ApiResponseParser _apiParser = ApiResponseParser();
  final JsonParser _jsonParser = JsonParser();
  final DataMerger _dataMerger = DataMerger();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<SyncResult> syncFromSource(
    SyncSource source, {
    Map<String, dynamic>? options,
  }) async {
    final startedAt = DateTime.now().millisecondsSinceEpoch;
    final sourceName = source.name;
    SyncStatus status = SyncStatus.success;
    int toolsAdded = 0;
    int toolsUpdated = 0;
    String? errorMessage;

    try {
      List<AIToolModel> tools = [];

      switch (source) {
        case SyncSource.aitoolsApi:
          final rawTools = await _aitoolsApi.fetchTools();
          tools = await _jsonParser.parseTools(rawTools, sourceName: sourceName);
          break;

        case SyncSource.aitoolsScraper:
          final rawTools = await _aitoolsScraper.scrapeTools();
          tools = await _jsonParser.parseTools(rawTools, sourceName: sourceName);
          break;

        case SyncSource.futuretoolsScraper:
          final rawTools = await _futuretoolsScraper.scrapeTools();
          tools = await _jsonParser.parseTools(rawTools, sourceName: sourceName);
          break;

        case SyncSource.github:
          final rawTools = await _githubParser.parseAwesomeAITools();
          tools = await _jsonParser.parseTools(rawTools, sourceName: sourceName);
          break;

        case SyncSource.openai:
          final rawTools = await _openaiClient.fetchPlugins();
          tools = await _apiParser.parseApiResponse(rawTools, sourceName);
          break;

        case SyncSource.huggingface:
          final spaces = await _huggingfaceClient.fetchSpaces(
            tags: ['tool', 'ai-tool'],
          );
          final models = await _huggingfaceClient.fetchModels(
            tags: ['tool', 'ai-tool'],
          );
          final spaceTools = await _apiParser.parseHuggingFaceSpaces(spaces);
          final modelTools = await _apiParser.parseHuggingFaceModels(models);
          tools = [...spaceTools, ...modelTools];
          break;

        case SyncSource.rapidapi:
          final endpoint = options?['endpoint'] as String?;
          if (endpoint == null) {
            throw Exception('RapidAPI endpoint is required');
          }
          final client = RapidApiClient();
          final rawTools = await client.fetchFromEndpoint(endpoint);
          tools = await _jsonParser.parseTools(rawTools, sourceName: sourceName);
          break;
      }

      // Merge tools into database
      final mergeResult = await _dataMerger.mergeTools(tools, sourceName);
      toolsAdded = mergeResult.added;
      toolsUpdated = mergeResult.updated;

      if (toolsAdded == 0 && toolsUpdated == 0) {
        status = SyncStatus.partial;
      }
    } catch (e) {
      status = SyncStatus.failed;
      errorMessage = e.toString();
    }

    final completedAt = DateTime.now().millisecondsSinceEpoch;

    // Save sync history
    await _saveSyncHistory(
      sourceName: sourceName,
      syncType: SyncType.manual,
      startedAt: startedAt,
      completedAt: completedAt,
      status: status,
      toolsAdded: toolsAdded,
      toolsUpdated: toolsUpdated,
      errorMessage: errorMessage,
    );

    return SyncResult(
      source: source,
      status: status,
      toolsAdded: toolsAdded,
      toolsUpdated: toolsUpdated,
      errorMessage: errorMessage,
    );
  }

  Future<List<SyncResult>> syncFromSources(
    List<SyncSource> sources, {
    Map<String, dynamic>? options,
    Function(SyncSource, SyncResult)? onProgress,
  }) async {
    final results = <SyncResult>[];

    for (var source in sources) {
      try {
        final result = await syncFromSource(source, options: options);
        results.add(result);
        onProgress?.call(source, result);
      } catch (e) {
        results.add(SyncResult(
          source: source,
          status: SyncStatus.failed,
          errorMessage: e.toString(),
        ));
      }
    }

    return results;
  }

  Future<void> _saveSyncHistory({
    required String sourceName,
    required SyncType syncType,
    required int startedAt,
    required int completedAt,
    required SyncStatus status,
    required int toolsAdded,
    required int toolsUpdated,
    String? errorMessage,
  }) async {
    final db = await _dbHelper.database;
    await db.insert(
      AppConstants.tableSyncHistory,
      {
        'source_name': sourceName,
        'sync_type': syncType.name,
        'started_at': startedAt,
        'completed_at': completedAt,
        'status': status.name,
        'tools_added': toolsAdded,
        'tools_updated': toolsUpdated,
        'error_message': errorMessage,
      },
    );
  }

  Future<List<SyncHistoryModel>> getSyncHistory({int limit = 50}) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableSyncHistory,
      orderBy: 'started_at DESC',
      limit: limit,
    );
    return maps.map((map) => SyncHistoryModel.fromMap(map)).toList();
  }
}

class SyncResult {
  final SyncSource source;
  final SyncStatus status;
  final int toolsAdded;
  final int toolsUpdated;
  final String? errorMessage;

  SyncResult({
    required this.source,
    required this.status,
    this.toolsAdded = 0,
    this.toolsUpdated = 0,
    this.errorMessage,
  });

  bool get isSuccess => status == SyncStatus.success;
  bool get isFailed => status == SyncStatus.failed;
  bool get isPartial => status == SyncStatus.partial;
}

