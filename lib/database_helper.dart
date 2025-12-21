import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      String path = join(await getDatabasesPath(), 'stockly.db');
      print("Database path: $path");
      return await openDatabase(
        path,
        version: 6,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      print("Error initializing database: $e");
      rethrow;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    print("Creating tables...");
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE,
        name TEXT,
        password TEXT,
        phone TEXT,
        user_code TEXT
      )
    ''');
    
    await _createItemsTable(db);
    await _createAdjustmentsTable(db);
    await _seedData(db);

    print("Tables created.");
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      print("Upgrading database to version 2...");
      await _createItemsTable(db);
      await _seedData(db);
    }
    if (oldVersion < 3) {
      print("Upgrading database to version 3 (Adding missing items)...");
      await _seedMissingItems(db);
    }
    if (oldVersion < 4) {
      print("Upgrading database to version 4 (Adding last_updated)...");
      await db.execute("ALTER TABLE items ADD COLUMN last_updated TEXT");
    }
    if (oldVersion < 5) {
      print("Upgrading database to version 5 (Adding phone & user_code)...");
      await db.execute("ALTER TABLE users ADD COLUMN phone TEXT");
      await db.execute("ALTER TABLE users ADD COLUMN user_code TEXT");
    }
    if (oldVersion < 6) {
      print("Upgrading database to version 6 (Adding batch_number, expiry_date & stock_adjustments)...");
      await db.execute("ALTER TABLE items ADD COLUMN batch_number TEXT");
      await db.execute("ALTER TABLE items ADD COLUMN expiry_date TEXT");
      await _createAdjustmentsTable(db);
    }
  }

  Future<void> _createItemsTable(Database db) async {
    await db.execute('''
      CREATE TABLE items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        code TEXT,
        image TEXT,
        category TEXT,
        masuk INTEGER,
        keluar INTEGER,
        stok INTEGER,
        harga_jual REAL,
        batch_number TEXT,
        expiry_date TEXT,
        last_updated TEXT
      )
    ''');
  }

  Future<void> _createAdjustmentsTable(Database db) async {
    await db.execute('''
      CREATE TABLE stock_adjustments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        item_id INTEGER,
        adjustment_type TEXT,
        quantity INTEGER,
        reason TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (item_id) REFERENCES items (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _seedData(Database db) async {
    print("Seeding initial data...");
    List<Map<String, dynamic>> initialItems = [
      // Makanan
      {'name': 'Potabee barbeque 68 gr', 'code': '12468', 'image': 'lib/assets/potabee.png', 'category': 'Makanan & Minuman', 'masuk': 0, 'keluar': 5, 'stok': 55, 'harga_jual': 12500},
      {'name': 'Dairy Milk Chocolate', 'code': '55221', 'image': 'lib/assets/dairymilk.png', 'category': 'Makanan & Minuman', 'masuk': 50, 'keluar': 10, 'stok': 120, 'harga_jual': 25000},
      {'name': 'Susu Milo Cholate', 'code': '66255', 'image': 'lib/assets/milo.png', 'category': 'Makanan & Minuman', 'masuk': 20, 'keluar': 20, 'stok': 180, 'harga_jual': 8500},
      {'name': 'Pocari Sweat', 'code': '53791', 'image': 'lib/assets/pocari.png', 'category': 'Makanan & Minuman', 'masuk': 0, 'keluar': 110, 'stok': 10, 'harga_jual': 7500},
      {'name': 'Biskuit Marie Regal', 'code': '11342', 'image': 'lib/assets/marie.png', 'category': 'Makanan & Minuman', 'masuk': 240, 'keluar': 120, 'stok': 120, 'harga_jual': 15000},
      
      // Kosmetik
      {'name': 'Emina Bedak Tabur', 'code': '30001', 'image': 'lib/assets/emina.png', 'category': 'Kosmetik', 'masuk': 30, 'keluar': 15, 'stok': 85, 'harga_jual': 35000},
      {'name': 'Bedak Marcks', 'code': '30002', 'image': 'lib/assets/bedak.png', 'category': 'Kosmetik', 'masuk': 25, 'keluar': 10, 'stok': 65, 'harga_jual': 18000},
      {'name': 'Nivea Lip Balm', 'code': '30003', 'image': 'lib/assets/nivea.png', 'category': 'Kosmetik', 'masuk': 40, 'keluar': 20, 'stok': 100, 'harga_jual': 22000},
      {'name': 'Barenbliss Lipstick', 'code': '30004', 'image': 'lib/assets/lips.png', 'category': 'Kosmetik', 'masuk': 15, 'keluar': 8, 'stok': 42, 'harga_jual': 45000},
      {'name': 'Sunscreen Azarine SPF 50', 'code': '30005', 'image': 'lib/assets/sunscreen.png', 'category': 'Kosmetik', 'masuk': 35, 'keluar': 18, 'stok': 77, 'harga_jual': 55000},
      
      // Obat
      {'name': 'Combi', 'code': '40001', 'image': 'lib/assets/combi.png', 'category': 'Obat-Obatan', 'masuk': 50, 'keluar': 25, 'stok': 125, 'harga_jual': 28000},
      {'name': 'Konicare', 'code': '40002', 'image': 'lib/assets/konicare.png', 'category': 'Obat-Obatan', 'masuk': 60, 'keluar': 30, 'stok': 150, 'harga_jual': 32000},
      {'name': 'Panadol', 'code': '40003', 'image': 'lib/assets/panadol.png', 'category': 'Obat-Obatan', 'masuk': 80, 'keluar': 40, 'stok': 200, 'harga_jual': 15000},
      {'name': 'Minyak Telon Plus', 'code': '40004', 'image': 'lib/assets/telon.png', 'category': 'Obat-Obatan', 'masuk': 45, 'keluar': 22, 'stok': 113, 'harga_jual': 25000},
      {'name': 'Bye Bye Fever Patch', 'code': '40005', 'image': 'lib/assets/fever.png', 'category': 'Obat-Obatan', 'masuk': 30, 'keluar': 15, 'stok': 75, 'harga_jual': 18000},
      
      // Toiletries
      {'name': 'Biore Body Foam', 'code': '50001', 'image': 'lib/assets/biore.png', 'category': 'Toiletries', 'masuk': 55, 'keluar': 28, 'stok': 137, 'harga_jual': 42000},
      {'name': 'Cetaphil Gentle Cleanser', 'code': '50002', 'image': 'lib/assets/cetaphil.png', 'category': 'Toiletries', 'masuk': 40, 'keluar': 20, 'stok': 100, 'harga_jual': 125000},
      {'name': 'Pasta Gigi Pepsodent', 'code': '50003', 'image': 'lib/assets/odol.png', 'category': 'Toiletries', 'masuk': 70, 'keluar': 35, 'stok': 175, 'harga_jual': 12000},
      {'name': 'Hada Labo Face Wash', 'code': '50004', 'image': 'lib/assets/labo.png', 'category': 'Toiletries', 'masuk': 48, 'keluar': 24, 'stok': 120, 'harga_jual': 38000},
      {'name': 'Zwitsal Kids', 'code': '50005', 'image': 'lib/assets/zwitsal.png', 'category': 'Toiletries', 'masuk': 65, 'keluar': 32, 'stok': 163, 'harga_jual': 28000},
    ];

    Batch batch = db.batch();
    for (var item in initialItems) {
      batch.insert('items', item);
    }
    await batch.commit(noResult: true);
  }

  Future<void> _seedMissingItems(Database db) async {
    List<Map<String, dynamic>> missingItems = [
      {'name': 'Barenbliss Lipstick', 'code': '30004', 'image': 'lib/assets/lips.png', 'category': 'Kosmetik', 'masuk': 15, 'keluar': 8, 'stok': 42, 'harga_jual': 45000},
      {'name': 'Sunscreen Azarine SPF 50', 'code': '30005', 'image': 'lib/assets/sunscreen.png', 'category': 'Kosmetik', 'masuk': 35, 'keluar': 18, 'stok': 77, 'harga_jual': 55000},
      {'name': 'Bye Bye Fever Patch', 'code': '40005', 'image': 'lib/assets/fever.png', 'category': 'Obat-Obatan', 'masuk': 30, 'keluar': 15, 'stok': 75, 'harga_jual': 18000},
      {'name': 'Hada Labo Face Wash', 'code': '50004', 'image': 'lib/assets/labo.png', 'category': 'Toiletries', 'masuk': 48, 'keluar': 24, 'stok': 120, 'harga_jual': 38000},
    ];

    Batch batch = db.batch();
    for (var item in missingItems) {
      batch.insert('items', item);
    }
    await batch.commit(noResult: true);
  }

  // Register new user
  Future<int> registerUser(Map<String, dynamic> user) async {
    try {
      Database db = await database;
      print("Registering user: ${user['email']}");
      return await db.insert('users', user);
    } catch (e) {
      print("Error registering user: $e");
      return -1; // Error code (e.g., email already exists)
    }
  }

  // Login user
  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    try {
      Database db = await database;
      print("Logging in user: $email");
      List<Map<String, dynamic>> result = await db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
      );

      if (result.isNotEmpty) {
        print("User found: ${result.first['name']}");
        return result.first;
      } else {
        print("User not found or password incorrect.");
        return null; // Return null if user not found
      }
    } catch (e) {
      print("Login error: $e");
      throw Exception("Login error: $e");
    }
  }

  // === ITEMS CRUD ===

  Future<List<Map<String, dynamic>>> getItems(String? category, String? searchQuery) async {
    Database db = await database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (category != null && category.isNotEmpty) {
      whereClause += 'category = ?';
      whereArgs.add(category);
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += '(name LIKE ? OR code LIKE ?)';
      whereArgs.add('%$searchQuery%');
      whereArgs.add('%$searchQuery%');
    }

    return await db.query(
      'items',
      where: whereClause.isEmpty ? null : whereClause,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
    );
  }

  Future<List<Map<String, dynamic>>> getAllItems() async {
    Database db = await database;
    return await db.query('items');
  }

  Future<int> updateItem(Map<String, dynamic> item) async {
    Database db = await database;
    return await db.update(
      'items',
      item,
      where: 'id = ?',
      whereArgs: [item['id']],
    );
  }

  // Update user profile
  Future<int> updateUser(Map<String, dynamic> user) async {
    final db = await database;
    return await db.update('users', user, where: 'id = ?', whereArgs: [user['id']]);
  }

  // Change password
  Future<int> changePassword(String email, String newPassword) async {
    final db = await database;
    return await db.update('users', {'password': newPassword}, where: 'email = ?', whereArgs: [email]);
  }
}
