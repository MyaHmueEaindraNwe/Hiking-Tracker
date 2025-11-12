import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import '../models/hike.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('hikes.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getApplicationDocumentsDirectory();
    final path = join(dbPath.path, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const boolType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';
    const textTypeNullable = 'TEXT';

    await db.execute('''
CREATE TABLE hikes (
  id $idType,
  name $textType,
  location $textType,
  date $textType,
  parkingAvailable $boolType,
  length $realType,
  difficulty $textType,
  description $textTypeNullable,
  imagePath $textTypeNullable,
  weatherCondition $textTypeNullable,
  recommendedGear $textTypeNullable
)
''');
  }

  Future<Hike> create(Hike hike) async {
    final db = await instance.database;
    final id = await db.insert('hikes', hike.toMap());
    return hike.copyWith(id: id);
  }

  Future<Hike> readHike(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'hikes',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Hike.fromMap(maps.first);
    } else {
      throw Exception('ID $id not found');
    }
  }

  Future<List<Hike>> readAllHikes() async {
    final db = await instance.database;
    final result = await db.query('hikes', orderBy: 'date DESC');
    return result.map((json) => Hike.fromMap(json)).toList();
  }

  Future<int> update(Hike hike) async {
    final db = await instance.database;
    return db.update(
      'hikes',
      hike.toMap(),
      where: 'id = ?',
      whereArgs: [hike.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      'hikes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAll() async {
    final db = await instance.database;
    return await db.delete('hikes');
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}

// Extension to add copyWith method to Hike class
extension HikeCopyWith on Hike {
  Hike copyWith({
    int? id,
    String? name,
    String? location,
    DateTime? date,
    bool? parkingAvailable,
    double? length,
    String? difficulty,
    String? description,
    String? imagePath,
    String? weatherCondition,
    String? recommendedGear,
  }) {
    return Hike(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      date: date ?? this.date,
      parkingAvailable: parkingAvailable ?? this.parkingAvailable,
      length: length ?? this.length,
      difficulty: difficulty ?? this.difficulty,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      weatherCondition: weatherCondition ?? this.weatherCondition,
      recommendedGear: recommendedGear ?? this.recommendedGear,
    );
  }
}