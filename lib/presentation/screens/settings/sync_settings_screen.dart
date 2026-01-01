import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/navigation_actions.dart';
import '../../../services/api/base_api_client.dart';
import '../../../services/api/openai_api_client.dart';
import '../../../services/api/rapidapi_client.dart';
import '../../../services/api/huggingface_client.dart';

class SyncSettingsScreen extends ConsumerStatefulWidget {
  const SyncSettingsScreen({super.key});

  @override
  ConsumerState<SyncSettingsScreen> createState() => _SyncSettingsScreenState();
}

class _SyncSettingsScreenState extends ConsumerState<SyncSettingsScreen> {
  final Map<String, TextEditingController> _apiKeyControllers = {};
  bool _autoSyncEnabled = false;
  String _syncFrequency = 'daily';

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _apiKeyControllers['openai'] = TextEditingController();
    _apiKeyControllers['rapidapi'] = TextEditingController();
    _apiKeyControllers['huggingface'] = TextEditingController();
    _loadApiKeys();
  }

  Future<void> _loadApiKeys() async {
    // Load saved API keys (masked)
    // In a real implementation, you'd load from secure storage
    setState(() {});
  }

  @override
  void dispose() {
    for (var controller in _apiKeyControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sync Settings'),
        leading: NavigationActions.buildLeading(context),
        actions: NavigationActions.buildAppBarActions(context),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Auto Sync Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Automatic Sync',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('Enable Auto Sync'),
                    subtitle: const Text('Automatically sync tools in the background'),
                    value: _autoSyncEnabled,
                    onChanged: (value) {
                      setState(() {
                        _autoSyncEnabled = value;
                      });
                    },
                  ),
                  if (_autoSyncEnabled) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _syncFrequency,
                      decoration: const InputDecoration(
                        labelText: 'Sync Frequency',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'hourly', child: Text('Hourly')),
                        DropdownMenuItem(value: 'daily', child: Text('Daily')),
                        DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _syncFrequency = value ?? 'daily';
                        });
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // API Keys Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'API Keys',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Enter API keys for services that require authentication.',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  
                  // OpenAI API Key
                  _buildApiKeyField(
                    'OpenAI',
                    'openai',
                    'Required for OpenAI tools sync',
                    Icons.smart_toy,
                  ),

                  const SizedBox(height: 12),

                  // RapidAPI Key
                  _buildApiKeyField(
                    'RapidAPI',
                    'rapidapi',
                    'Required for RapidAPI endpoints',
                    Icons.api,
                  ),

                  const SizedBox(height: 12),

                  // Hugging Face Key (optional)
                  _buildApiKeyField(
                    'Hugging Face',
                    'huggingface',
                    'Optional - increases rate limits',
                    Icons.psychology,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Save Button
          ElevatedButton.icon(
            onPressed: _saveSettings,
            icon: const Icon(Icons.save),
            label: const Text('Save Settings'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApiKeyField(
    String label,
    String key,
    String hint,
    IconData icon,
  ) {
    final controller = _apiKeyControllers[key]!;
    final isObscured = ValueNotifier<bool>(true);

    return ValueListenableBuilder<bool>(
      valueListenable: isObscured,
      builder: (context, obscured, child) {
        return TextField(
          controller: controller,
          obscureText: obscured,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: Icon(icon),
            suffixIcon: IconButton(
              icon: Icon(obscured ? Icons.visibility : Icons.visibility_off),
              onPressed: () {
                isObscured.value = !obscured;
              },
            ),
            border: const OutlineInputBorder(),
          ),
        );
      },
    );
  }

  Future<void> _saveSettings() async {
    try {
      // Save API keys
      for (var entry in _apiKeyControllers.entries) {
        final key = entry.key;
        final value = entry.value.text.trim();
        
        if (value.isNotEmpty) {
          // Save to secure storage
          final client = _getApiClient(key);
          if (client != null) {
            await client.setApiKey(value);
          }
        }
      }

      // Save auto-sync settings
      // In a real implementation, save to SharedPreferences or similar

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Settings saved successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving settings: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  BaseApiClient? _getApiClient(String key) {
    switch (key) {
      case 'openai':
        return OpenAIApiClient();
      case 'rapidapi':
        return RapidApiClient();
      case 'huggingface':
        return HuggingFaceClient();
      default:
        return null;
    }
  }
}

