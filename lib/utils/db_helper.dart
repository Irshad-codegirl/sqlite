import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqlitelocalstorage/models/note_model.dart';

class DatabaseHelper {
  static DatabaseHelper? _databaseHelper; // Singleton instance
  static Database? _database; // Singleton Database

  String noteTable = 'note_table';
  String colId = 'id';
  String colTitle = 'title';
  String colDescription = 'description';
  String colDate = 'date';
  String colPriority = 'priority';

  DatabaseHelper._createInstance();

  factory DatabaseHelper() {
    _databaseHelper ??= DatabaseHelper._createInstance();
    return _databaseHelper!;
  }

  Future<Database> get database async {
    _database ??= await initializeDatabase();
    return _database!;
  }

  Future<Database> initializeDatabase() async {
    Directory directory = await getApplicationDocumentsDirectory();
    String path = '${directory.path}/notes.db';

    var notesDatabase = await openDatabase(
      path,
      version: 1,
      onCreate: _createDb,
    );
    return notesDatabase;
  }

  void _createDb(Database db, int newVersion) async {
    await db.execute(
      'CREATE TABLE $noteTable($colId INTEGER PRIMARY KEY AUTOINCREMENT, '
      '$colTitle TEXT, $colDescription TEXT, $colPriority INTEGER, $colDate TEXT)',
    );
  }

  // Fetch all Note objects from Database
  Future<List<Map<String, dynamic>>> getNoteMapList() async {
    Database db = await database;
    var result = await db.query(noteTable, orderBy: '$colPriority ASC');
    return result;
  }

  // Insert Note object to Database
  Future<int> insertNote(NoteModel note) async {
    Database db = await database;
    var result = await db.insert(noteTable, note.toMap());
    return result;
  }

  // Update Note object and save it to Database
  Future<int> updateNote(NoteModel note) async {
    Database db = await database;
    var result = await db.update(
      noteTable,
      note.toMap(),
      where: '$colId = ?',
      whereArgs: [note.id],
    );
    return result;
  }

  // Delete a Note object from Database
  Future<int> deleteNote(int id) async {
    Database db = await database;
    int result = await db.delete(
      noteTable,
      where: '$colId = ?',
      whereArgs: [id],
    );
    return result;
  }

  // Get number of Note objects in Database
  Future<int?> getCount() async {
    Database db = await database;
    List<Map<String, dynamic>> x = await db.rawQuery(
      'SELECT COUNT (*) from $noteTable',
    );
    int? result = Sqflite.firstIntValue(x);
    return result;
  }

  // Get List<NoteModel> from database
  Future<List<NoteModel>> getNoteList() async {
    var noteMapList = await getNoteMapList(); // Get Map List
    int count = noteMapList.length;

    List<NoteModel> noteList = [];
    for (int i = 0; i < count; i++) {
      noteList.add(NoteModel.fromMapObject(noteMapList[i]));
    }
    return noteList;
  }
}
