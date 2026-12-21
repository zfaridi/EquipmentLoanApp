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

  factory User.fromMap(Map<dynamic, dynamic> map) { //converts stored data back into user object
    return User.load( //preserves original UUID
      userId: map['userId'] as String,
      firstName: map['firstName'] as String,
      lastName: map['lastName'] as String,
      email: map['email'] as String,
      userType: map['userType'] as String,
    );
  }

  Map<String, String> toMap() { 
    return {
      'userId': userId,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'userType': userType,
    };
  }
}