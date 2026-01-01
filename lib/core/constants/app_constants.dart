class AppConstants {
  // Database
  static const String databaseName = 'ai_tools.db';
  static const int databaseVersion = 5; // Updated for many-to-many categories

  // Table names
  static const String tableUsers = 'users';
  static const String tableCategories = 'categories';
  static const String tableAITools = 'ai_tools';
  static const String tableToolCategories = 'tool_categories'; // Junction table
  static const String tableAIModels = 'ai_models';
  static const String tableProsCons = 'pros_cons';
  static const String tableComparisons = 'comparisons';
  static const String tableFavorites = 'favorites';
  static const String tableRecentViews = 'recent_views';
  static const String tableSyncHistory = 'sync_history';
  static const String tableExternalSources = 'external_sources';

  // App info
  static const String appName = 'AI Tools';
  static const String appVersion = '1.0.0';
}
