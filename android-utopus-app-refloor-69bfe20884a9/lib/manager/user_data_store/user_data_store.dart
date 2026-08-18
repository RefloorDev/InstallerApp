import 'package:rxdart/rxdart.dart';

import '../../common/utilites/logger.dart';
import '../../model/login_credentials.dart';
import '../../model/user_data.dart';
import '../../model/remember_me.dart';
import '../data_base/db_manager.dart';

class UserDataStore {
  final DBManager _dbManager;
  UserData? _user;

  BehaviorSubject<void> _permissionChanged = BehaviorSubject();
  Stream<void> get permissionChanged => _permissionChanged;
  UserDataStore(this._dbManager);

  Future<UserData?> getUser() async {
    final user = await _dbManager.queryAllRows<UserData>();

    if (user.isNotEmpty) {
      Map<String, dynamic> userMap = Map.from(user.first);
      // SQLite stores booleans as integers (0/1); convert back before deserializing
      if (userMap['isParentStaff'] is int) {
        userMap['isParentStaff'] = userMap['isParentStaff'] == 1;
      }

      _user = UserData.fromJson(userMap);
      return _user;
    } else {
      return null;
    }
  }

  Future<int> insert(UserData u) async {
    printLog("APPLOG", "Insert message");
    await _dbManager.delete<UserData>();
    final userJson = u.toJson();
    // SQLite doesn't support bool — convert to int
    userJson['isParentStaff'] = u.isParentStaff ? 1 : 0;

    return _dbManager.insert<UserData>(userJson);
  }
  Future<int> update(UserData u) async {
    printLog("APPLOG", "Insert message");
    await _dbManager.delete<UserData>();
    final userJson = u.toJson();
    return _dbManager.update<UserData>(userJson);
  }


  Future<int> deleteUser() async {
    _user = null;

    return _dbManager.delete<UserData>();
  }

  Future<RememberMe?> getRememberMe() async {
    final list = await _dbManager.queryAllRows<RememberMe>();
    if (list.isNotEmpty) {
      Map<String, dynamic> rememberMeMap = Map.from(list.first);
      return RememberMe.fromJson(rememberMeMap);
    }
    return null;
  }

  Future<int> saveRememberMe(RememberMe r) async {
    await _dbManager.delete<RememberMe>();
    final rememberMeJson = r.toJson();
    return _dbManager.insert<RememberMe>(rememberMeJson);
  }

  Future<int> deleteRememberMe() async {
    return _dbManager.delete<RememberMe>();
  }

  Future<LoginCredentials?> getLoginCredentials() async {
    final list = await _dbManager.queryAllRows<LoginCredentials>();
    if (list.isNotEmpty) {
      return LoginCredentials.fromJson(Map.from(list.first));
    }
    return null;
  }

  Future<int> saveLoginCredentials(LoginCredentials c) async {
    await _dbManager.delete<LoginCredentials>();
    return _dbManager.insert<LoginCredentials>(c.toJson());
  }

  Future<int> deleteLoginCredentials() async {
    return _dbManager.delete<LoginCredentials>();
  }
}