import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {

  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async{

    if(_database != null) return _database!;

    _database = await _initDB('notes.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async{

    final dbPath = await getDatabasesPath();
    final path = join(dbPath,filePath);

    return await openDatabase(
        path,
        version:1,
        onCreate:_createDB
    );
  }

  Future _createDB(Database db,int version) async{

    await db.execute('''
    CREATE TABLE notes(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT,
      description TEXT,
      date TEXT,
      isDone INTEGER
    )
    ''');
  }

  Future<int> insertNote(Map<String,dynamic> row) async{

    final db = await instance.database;
    return await db.insert('notes',row);
  }

  Future<List<Map<String,dynamic>>> getNotes() async{

    final db = await instance.database;
    return await db.query('notes',orderBy:'id DESC');
  }

  Future<int> updateNote(Map<String,dynamic> row) async{

    final db = await instance.database;

    return await db.update(
        'notes',
        row,
        where:'id=?',
        whereArgs:[row['id']]
    );
  }

  Future<int> deleteNote(int id) async{

    final db = await instance.database;

    return await db.delete(
        'notes',
        where:'id=?',
        whereArgs:[id]
    );
  }
}