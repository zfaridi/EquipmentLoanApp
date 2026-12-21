import 'package:uuid/uuid.dart';

final _uuid = const Uuid(); //automatically geenrate a unique id for each record

class User {
  final String userId;
  final String firstName;
  final String lastName;
  final String email;
  final String userType;

  User.load({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.userType,
  });

  User({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.userType,
  }) : userId = _uuid.v4(); //assigns unique id

  String get fullName {
    return '$firstName $lastName';
  }
}