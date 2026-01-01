import 'dart:convert';
import 'dart:io';
import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/constants/app_constants.dart';
import '../../models/ai_tool_model.dart';
import 'ai_model_dao.dart';
import 'pros_cons_dao.dart';
import 'tool_category_dao.dart';

class AIToolDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final AIModelDao _modelDao = AIModelDao();
  final ProsConsDao _prosConsDao = ProsConsDao();
  final ToolCategoryDao _toolCategoryDao = ToolCategoryDao();

  Future<int> insert(AIToolModel tool) async {
    final db = await _dbHelper.database;
    final toolId = await db.insert(AppConstants.tableAITools, tool.toMap());
    
    // Insert categories into junction table
    if (tool.categoryIds.isNotEmpty) {
      await _toolCategoryDao.setToolCategories(toolId, tool.categoryIds);
    }
    
    // Insert models if provided
    if (tool.models != null && tool.models!.isNotEmpty) {
      for (var model in tool.models!) {
        await _modelDao.insert(model.copyWith(toolId: toolId));
      }
    }
    
    // Insert pros/cons if provided
    if (tool.prosCons != null && tool.prosCons!.isNotEmpty) {
      for (var prosCons in tool.prosCons!) {
        await _prosConsDao.insert(prosCons.copyWith(toolId: toolId));
      }
    }
    
    return toolId;
  }

  Future<List<AIToolModel>> findAll({int? categoryId, int? userId, String? searchQuery}) async {
    // #region agent log
    try {
      final logFile = File(r'c:\MY FILES\Applications\AI_Tools\.cursor\debug.log');
      await logFile.writeAsString('${jsonEncode({"id":"log_dao_findall_entry","timestamp":DateTime.now().millisecondsSinceEpoch,"location":"ai_tool_dao.dart:findAll","message":"findAll started","data":{"categoryId":categoryId,"userId":userId,"searchQuery":searchQuery},"sessionId":"debug-session","runId":"run1","hypothesisId":"B"})}\n', mode: FileMode.append);
    } catch (e) {}
    // #endregion
    
    final db = await _dbHelper.database;
    // #region agent log
    try {
      final logFile = File(r'c:\MY FILES\Applications\AI_Tools\.cursor\debug.log');
      await logFile.writeAsString('${jsonEncode({"id":"log_dao_findall_db","timestamp":DateTime.now().millisecondsSinceEpoch,"location":"ai_tool_dao.dart:findAll","message":"Database obtained","data":{},"sessionId":"debug-session","runId":"run1","hypothesisId":"B"})}\n', mode: FileMode.append);
    } catch (e) {}
    // #endregion
    
    final List<Map<String, dynamic>> maps;
    final List<dynamic> whereArgs = [];
    final List<String> whereConditions = [];

    // Handle category filtering using junction table
    if (categoryId != null) {
      // Use JOIN with junction table for category filtering
      final List<String> queryConditions = ['tc.category_id = ?'];
      whereArgs.add(categoryId);
      
      if (userId != null) {
        queryConditions.add('(t.user_id = ? OR t.user_id IS NULL)');
        whereArgs.add(userId);
      }
      
      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryConditions.add('t.name LIKE ?');
        whereArgs.add('%$searchQuery%');
      }
      
      final query = '''
        SELECT DISTINCT t.* FROM ${AppConstants.tableAITools} t
        INNER JOIN ${AppConstants.tableToolCategories} tc ON t.id = tc.tool_id
        WHERE ${queryConditions.join(' AND ')}
        ORDER BY t.name ASC
      ''';
      
      maps = await db.rawQuery(query, whereArgs);
    } else {
      // No category filter, use regular query
      if (userId != null) {
        whereConditions.add('(user_id = ? OR user_id IS NULL)');
        whereArgs.add(userId);
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        whereConditions.add('name LIKE ?');
        whereArgs.add('%$searchQuery%');
      }

      final whereClause = whereConditions.isNotEmpty
          ? whereConditions.join(' AND ')
          : null;

      maps = await db.query(
        AppConstants.tableAITools,
        where: whereClause,
        whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
        orderBy: 'name ASC',
      );
    }


    // #region agent log
    try {
      final logFile = File(r'c:\MY FILES\Applications\AI_Tools\.cursor\debug.log');
      await logFile.writeAsString('${jsonEncode({"id":"log_dao_findall_maps","timestamp":DateTime.now().millisecondsSinceEpoch,"location":"ai_tool_dao.dart:findAll","message":"Query completed","data":{"count":maps.length},"sessionId":"debug-session","runId":"run1","hypothesisId":"B"})}\n', mode: FileMode.append);
    } catch (e) {}
    // #endregion

    // Load categoryIds for each tool
    final toolIds = maps.map((m) => m['id'] as int).toList();
    final Map<int, List<int>> categoryIdsMap = {};
    if (toolIds.isNotEmpty) {
      for (final toolId in toolIds) {
        final categoryIds = await _toolCategoryDao.getCategoryIdsByToolId(toolId);
        categoryIdsMap[toolId] = categoryIds;
      }
    }
    
    final tools = maps.map((map) {
      final toolId = map['id'] as int;
      return AIToolModel.fromMap(map, categoryIds: categoryIdsMap[toolId] ?? []);
    }).toList();
    
    // #region agent log
    try {
      final logFile = File(r'c:\MY FILES\Applications\AI_Tools\.cursor\debug.log');
      await logFile.writeAsString('${jsonEncode({"id":"log_dao_findall_loading","timestamp":DateTime.now().millisecondsSinceEpoch,"location":"ai_tool_dao.dart:findAll","message":"Loading related data","data":{"toolCount":tools.length},"sessionId":"debug-session","runId":"run1","hypothesisId":"B"})}\n', mode: FileMode.append);
    } catch (e) {}
    // #endregion
    
    // Batch load related data for all tools at once
    if (toolIds.isNotEmpty) {
      final modelsMap = await _modelDao.findByToolIds(toolIds);
      final prosConsMap = await _prosConsDao.findByToolIds(toolIds);
      
      // Assign related data to each tool
      for (var i = 0; i < tools.length; i++) {
        final tool = tools[i];
        if (tool.id != null) {
          final models = modelsMap[tool.id] ?? [];
          final prosCons = prosConsMap[tool.id] ?? [];
          tools[i] = tool.copyWith(models: models, prosCons: prosCons);
        }
      }
    }

    // #region agent log
    try {
      final logFile = File(r'c:\MY FILES\Applications\AI_Tools\.cursor\debug.log');
      await logFile.writeAsString('${jsonEncode({"id":"log_dao_findall_complete","timestamp":DateTime.now().millisecondsSinceEpoch,"location":"ai_tool_dao.dart:findAll","message":"findAll completed","data":{"count":tools.length},"sessionId":"debug-session","runId":"run1","hypothesisId":"B"})}\n', mode: FileMode.append);
    } catch (e) {}
    // #endregion

    return tools;
  }

  Future<AIToolModel?> findById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableAITools,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    
    // Load categoryIds from junction table
    final categoryIds = await _toolCategoryDao.getCategoryIdsByToolId(id);
    final tool = AIToolModel.fromMap(maps.first, categoryIds: categoryIds);
    final models = await _modelDao.findByToolId(id);
    final prosCons = await _prosConsDao.findByToolId(id);
    
    return tool.copyWith(models: models, prosCons: prosCons);
  }

  Future<int> update(AIToolModel tool) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      AppConstants.tableAITools,
      tool.toMap(),
      where: 'id = ?',
      whereArgs: [tool.id],
    );

    // Update categories in junction table
    if (tool.id != null) {
      await _toolCategoryDao.setToolCategories(tool.id!, tool.categoryIds);
      
      if (tool.models != null) {
        // Delete existing models and insert new ones
        await _modelDao.deleteByToolId(tool.id!);
        for (var model in tool.models!) {
          await _modelDao.insert(model.copyWith(toolId: tool.id!));
        }
      }

      if (tool.prosCons != null) {
        // Delete existing pros/cons and insert new ones
        await _prosConsDao.deleteByToolId(tool.id!);
        for (var prosCons in tool.prosCons!) {
          await _prosConsDao.insert(prosCons.copyWith(toolId: tool.id!));
        }
      }
    }

    return count;
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    // Models and pros/cons will be deleted automatically due to CASCADE
    return await db.delete(
      AppConstants.tableAITools,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

