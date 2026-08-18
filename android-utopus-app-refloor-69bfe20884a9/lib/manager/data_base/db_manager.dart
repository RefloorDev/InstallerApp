import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../common/utilites/logger.dart';


class DBManager {
  static Database? _database;
  int versionCode=6;
  static final Map<String, List<Map<String, dynamic>>> _webDb = {};

  Future<Database> get database async {

    if (_database == null) {
      _database = await initDB();
      return _database!;
    } else {
      if (await _database!.getVersion() < versionCode){
        printLog("versionCode", _database!.getVersion());
        _database = await initDB();
        return _database!;
      }

      return _database!;
    }
  }

  initDB() async {
    String dbPaths = await getDatabasesPath();
    String path = join(dbPaths, 'reflore.db');
    print(path);
    return await openDatabase(path, version: versionCode, onUpgrade: _onUpgrade,onCreate: (db, version) async {
      String script = await rootBundle.loadString("script/local_db/db_struct.sql");
      List<String> scripts = script.split(";");

      scripts.forEach((v) {
        if (v.isNotEmpty) {
          print(v.trim());
          db.execute(v.trim());
        }
      });
    });
  }

  void _onUpgrade(Database db, int oldVersion, int newVersion) async {
    printLog("oldVersion", oldVersion);
    printLog("newVersion", newVersion);
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS RememberMe (
          email TEXT,
          password TEXT,
          isRemember INTEGER
        )
      ''');
    }
    if (oldVersion < 3) {
      final columns = await db.rawQuery('PRAGMA table_info(UserData)');
      final exists = columns.any((col) => col['name'] == 'isParentStaff');
      if (!exists) {
        await db.execute(
          'ALTER TABLE UserData ADD COLUMN isParentStaff INTEGER DEFAULT 0',
        );
      }
    }
    if (oldVersion < 4) {
      final columns = await db.rawQuery('PRAGMA table_info(UserData)');
      final exists = columns.any((col) => col['name'] == 'installer_user');
      if (!exists) {
        await db.execute(
          'ALTER TABLE UserData ADD COLUMN installer_user INTEGER DEFAULT 0',
        );
      }
    }
    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS LoginCredentials (
          email TEXT,
          password TEXT
        )
      ''');
    }
    if (oldVersion < 6) {
      final columns = await db.rawQuery('PRAGMA table_info(UserData)');
      final exists = columns.any((col) => col['name'] == 'installer_user');
      if (!exists) {
        await db.execute(
          'ALTER TABLE UserData ADD COLUMN installer_user INTEGER DEFAULT 0',
        );
      }
    }
  }

  Future<int> insert<T>(Map<String, dynamic> row) async {
    printLog("SQLFLITE:: data insert : ",row);
    if (kIsWeb) {
      final list = _webDb[T.toString()] ??= [];
      list.add(row);
      return 1;
    }
    final db = await database;

    final result = db.insert(T.toString(), row);

    result.catchError((e) {
      printLog("SQLFLITE:: Error on insert", e.toString());
    });

    return result;
  }

  Future<List<Map<String, dynamic>>> queryAllRows<T>() async {
    if (kIsWeb) {
      return _webDb[T.toString()] ?? [];
    }
    Database db = await database;

    final result = db.query(T.toString());

    result.catchError((e) {
      printLog("SQLFLITE:: Error on query", e.toString());
    });

    return result;
  }

  Future<int> update<T>(Map<String, dynamic> row) async {
    print("data update:$row");
    if (kIsWeb) {
      final list = _webDb[T.toString()] ??= [];
      if (T.toString() == 'UserData') {
        list.clear();
        list.add(row);
      } else {
        String id = row['id']?.toString() ?? '';
        final index = list.indexWhere((element) => (element['id']?.toString() ?? '') == id);
        if (index != -1) {
          list[index] = row;
        } else {
          list.add(row);
        }
      }
      return 1;
    }
    Database db = await database;
    String id = row['id'].toString();

    final result =
    db.update(T.toString(), row, where: '$id = ?', whereArgs: [id]);

    result.catchError((e) {
      printLog("SQLFLITE:: Error on update", e.toString());
    });

    return result;
  }

  Future<int> delete<T>() async {
    if (kIsWeb) {
      _webDb.remove(T.toString());
      return 1;
    }
    final db = await database;

    final result = db.delete(T.toString());

    result.catchError((e) {
      printLog("SQLFLITE:: Error on delete all", e.toString());
    });

    return result;
  }



}