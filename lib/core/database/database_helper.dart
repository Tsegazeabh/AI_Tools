import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../constants/app_constants.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('${AppConstants.databaseName}');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableUsers} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        role TEXT NOT NULL DEFAULT 'user'
      )
    ''');

    // Categories table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableCategories} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT UNIQUE NOT NULL,
        description TEXT,
        icon_name TEXT,
        created_at INTEGER NOT NULL,
        user_id INTEGER,
        FOREIGN KEY (user_id) REFERENCES ${AppConstants.tableUsers}(id) ON DELETE CASCADE
      )
    ''');

    // AI Tools table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableAITools} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        official_website_url TEXT NOT NULL,
        summary TEXT,
        description TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        user_id INTEGER,
        FOREIGN KEY (user_id) REFERENCES ${AppConstants.tableUsers}(id) ON DELETE CASCADE
      )
    ''');

    // Tool Categories junction table (many-to-many)
    await db.execute('''
      CREATE TABLE ${AppConstants.tableToolCategories} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tool_id INTEGER NOT NULL,
        category_id INTEGER NOT NULL,
        FOREIGN KEY (tool_id) REFERENCES ${AppConstants.tableAITools}(id) ON DELETE CASCADE,
        FOREIGN KEY (category_id) REFERENCES ${AppConstants.tableCategories}(id) ON DELETE CASCADE,
        UNIQUE(tool_id, category_id)
      )
    ''');

    // AI Models table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableAIModels} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tool_id INTEGER NOT NULL,
        model_name TEXT NOT NULL,
        model_version TEXT,
        description TEXT,
        FOREIGN KEY (tool_id) REFERENCES ${AppConstants.tableAITools}(id) ON DELETE CASCADE
      )
    ''');

    // Pros and Cons table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableProsCons} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tool_id INTEGER NOT NULL,
        type TEXT NOT NULL CHECK(type IN ('pro', 'con')),
        content TEXT NOT NULL,
        FOREIGN KEY (tool_id) REFERENCES ${AppConstants.tableAITools}(id) ON DELETE CASCADE
      )
    ''');

    // Comparisons table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableComparisons} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tool1_id INTEGER NOT NULL,
        tool2_id INTEGER NOT NULL,
        comparison_notes TEXT,
        FOREIGN KEY (tool1_id) REFERENCES ${AppConstants.tableAITools}(id) ON DELETE CASCADE,
        FOREIGN KEY (tool2_id) REFERENCES ${AppConstants.tableAITools}(id) ON DELETE CASCADE
      )
    ''');

    // Favorites table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableFavorites} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        tool_id INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES ${AppConstants.tableUsers}(id) ON DELETE CASCADE,
        FOREIGN KEY (tool_id) REFERENCES ${AppConstants.tableAITools}(id) ON DELETE CASCADE,
        UNIQUE(user_id, tool_id)
      )
    ''');

    // Recent Views table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableRecentViews} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        tool_id INTEGER NOT NULL,
        viewed_at INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES ${AppConstants.tableUsers}(id) ON DELETE CASCADE,
        FOREIGN KEY (tool_id) REFERENCES ${AppConstants.tableAITools}(id) ON DELETE CASCADE
      )
    ''');

    // Create indexes for better performance
    await db.execute('''
      CREATE INDEX idx_tools_user ON ${AppConstants.tableAITools}(user_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_tool_categories_tool ON ${AppConstants.tableToolCategories}(tool_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_tool_categories_category ON ${AppConstants.tableToolCategories}(category_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_models_tool ON ${AppConstants.tableAIModels}(tool_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_proscons_tool ON ${AppConstants.tableProsCons}(tool_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_favorites_user ON ${AppConstants.tableFavorites}(user_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_favorites_tool ON ${AppConstants.tableFavorites}(tool_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_recentviews_user ON ${AppConstants.tableRecentViews}(user_id)
    ''');

    // Sync History table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableSyncHistory} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        source_name TEXT NOT NULL,
        sync_type TEXT NOT NULL CHECK(sync_type IN ('manual', 'automatic')),
        started_at INTEGER NOT NULL,
        completed_at INTEGER,
        status TEXT NOT NULL CHECK(status IN ('success', 'failed', 'partial')),
        tools_added INTEGER DEFAULT 0,
        tools_updated INTEGER DEFAULT 0,
        error_message TEXT
      )
    ''');

    // External Sources table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableExternalSources} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tool_id INTEGER NOT NULL,
        source_name TEXT NOT NULL,
        source_url TEXT,
        external_id TEXT,
        last_synced_at INTEGER NOT NULL,
        FOREIGN KEY (tool_id) REFERENCES ${AppConstants.tableAITools}(id) ON DELETE CASCADE
      )
    ''');

    // Indexes for sync tables
    await db.execute('''
      CREATE INDEX idx_sync_history_source ON ${AppConstants.tableSyncHistory}(source_name)
    ''');
    await db.execute('''
      CREATE INDEX idx_external_sources_tool ON ${AppConstants.tableExternalSources}(tool_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_external_sources_source ON ${AppConstants.tableExternalSources}(source_name)
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // Handle database migrations here
    if (oldVersion < 2) {
      // Migration to version 2: Add favorites and recent_views tables
      await db.execute('''
        CREATE TABLE IF NOT EXISTS ${AppConstants.tableFavorites} (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL,
          tool_id INTEGER NOT NULL,
          created_at INTEGER NOT NULL,
          FOREIGN KEY (user_id) REFERENCES ${AppConstants.tableUsers}(id) ON DELETE CASCADE,
          FOREIGN KEY (tool_id) REFERENCES ${AppConstants.tableAITools}(id) ON DELETE CASCADE,
          UNIQUE(user_id, tool_id)
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS ${AppConstants.tableRecentViews} (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL,
          tool_id INTEGER NOT NULL,
          viewed_at INTEGER NOT NULL,
          FOREIGN KEY (user_id) REFERENCES ${AppConstants.tableUsers}(id) ON DELETE CASCADE,
          FOREIGN KEY (tool_id) REFERENCES ${AppConstants.tableAITools}(id) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_favorites_user ON ${AppConstants.tableFavorites}(user_id)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_favorites_tool ON ${AppConstants.tableFavorites}(tool_id)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_recentviews_user ON ${AppConstants.tableRecentViews}(user_id)
      ''');
    }
    if (oldVersion < 3) {
      // Migration to version 3: Add sync_history and external_sources tables
      await db.execute('''
        CREATE TABLE IF NOT EXISTS ${AppConstants.tableSyncHistory} (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          source_name TEXT NOT NULL,
          sync_type TEXT NOT NULL CHECK(sync_type IN ('manual', 'automatic')),
          started_at INTEGER NOT NULL,
          completed_at INTEGER,
          status TEXT NOT NULL CHECK(status IN ('success', 'failed', 'partial')),
          tools_added INTEGER DEFAULT 0,
          tools_updated INTEGER DEFAULT 0,
          error_message TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS ${AppConstants.tableExternalSources} (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          tool_id INTEGER NOT NULL,
          source_name TEXT NOT NULL,
          source_url TEXT,
          external_id TEXT,
          last_synced_at INTEGER NOT NULL,
          FOREIGN KEY (tool_id) REFERENCES ${AppConstants.tableAITools}(id) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_sync_history_source ON ${AppConstants.tableSyncHistory}(source_name)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_external_sources_tool ON ${AppConstants.tableExternalSources}(tool_id)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_external_sources_source ON ${AppConstants.tableExternalSources}(source_name)
      ''');
    }
    if (oldVersion < 4) {
      // Migration to version 4: Add role column to users table
      await db.execute('''
        ALTER TABLE ${AppConstants.tableUsers} ADD COLUMN role TEXT NOT NULL DEFAULT 'user'
      ''');
    }
    if (oldVersion < 5) {
      // Migration to version 5: Support multiple categories per tool
      // Create junction table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS ${AppConstants.tableToolCategories} (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          tool_id INTEGER NOT NULL,
          category_id INTEGER NOT NULL,
          FOREIGN KEY (tool_id) REFERENCES ${AppConstants.tableAITools}(id) ON DELETE CASCADE,
          FOREIGN KEY (category_id) REFERENCES ${AppConstants.tableCategories}(id) ON DELETE CASCADE,
          UNIQUE(tool_id, category_id)
        )
      ''');

      // Migrate existing category_id to junction table
      await db.execute('''
        INSERT INTO ${AppConstants.tableToolCategories} (tool_id, category_id)
        SELECT id, category_id FROM ${AppConstants.tableAITools}
        WHERE category_id IS NOT NULL
      ''');

      // Create indexes
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_tool_categories_tool ON ${AppConstants.tableToolCategories}(tool_id)
      ''');
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_tool_categories_category ON ${AppConstants.tableToolCategories}(category_id)
      ''');

      // Note: We keep category_id column for backward compatibility during transition
      // It will be removed in a future migration if needed
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }
}
