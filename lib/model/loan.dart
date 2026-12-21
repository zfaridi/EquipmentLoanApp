import 'package:uuid/uuid.dart';

final _uuid = const Uuid();

class Loan {
  final String loanId;
  final String itemId;
  final String userId;
  final DateTime borrowedDateTime;
  final DateTime dueDateTime;
  final String? photoPath;

  Loan.load({
    required this.loanId,
    required this.itemId,
    required this.userId,
    required this.borrowedDateTime,
    required this.dueDateTime,
    this.photoPath,
  });

  Loan({
    required this.itemId,
    required this.userId,
    required this.borrowedDateTime,
    required this.dueDateTime,
    this.photoPath,
  }) : loanId = _uuid.v4();

  factory Loan.fromMap(Map<dynamic, dynamic> map) {
    return Loan.load(
      loanId: map['loanId'] as String,
      itemId: map['itemId'] as String,
      userId: map['userId'] as String,
      borrowedDateTime: map['borrowedDateTime'] as DateTime,
      dueDateTime: map['dueDateTime'] as DateTime,
      photoPath: map['photoPath'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'loanId': loanId,
      'itemId': itemId,
      'userId': userId,
      'borrowedDateTime': borrowedDateTime,
      'dueDateTime': dueDateTime,
      'photoPath': photoPath,
    };
  }
    
  factory Loan.fromJson(Map<String, dynamic> json) => Loan.load(
    loanId: json['loanId'] as String,
    itemId: json['itemId'] as String,
    userId: json['userId'] as String? ?? '',
    borrowedDateTime: DateTime.parse(json['borrowedDateTime'] as String),
    dueDateTime: DateTime.parse(json['dueDateTime'] as String),
    photoPath: json['photoPath'] as String?,
  );

  Map<String, Object> toJson() => {
    'loanId': loanId,
    'itemId': itemId,
    'userId': userId,
    'borrowedDateTime': borrowedDateTime.toString(),
    'dueDateTime': dueDateTime.toString(),
    if (photoPath != null) 'photoPath': photoPath!,
  };
}
