import 'package:equipment_loan_v1_starter_app/model/user.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

class UserLoadSave {
  final box = Hive.box('users');

  List<User> read() {
    return box.values.map((entry) {
      return User.fromMap(entry);
    }).toList();
  }

  Future<void> save(User user) async { //can be used for adding and editing users
    await box.put(user.userId, user.toMap());
  }

  Future<void> delete(User user) async {
    await box.delete(user.userId);
  }
}