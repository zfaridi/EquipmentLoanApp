import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:equipment_loan_v1_starter_app/json_functions/json_load_save.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

class LoanLoadSave {
  final box = Hive.box('loans');

  List<Loan> read() { //retrieves active loans from hIve
    final entries = box.get(
      'activeLoans',
      defaultValue: <dynamic>[],
    ) as List;

    return entries.map((entry) {
      return Loan.fromMap(entry);
    }).toList();
  }

  Future<void> save(List<Loan> loans) async { //stores the updated list of active loans
    final entries = loans.map((loan) {
      return loan.toMap();
    }).toList();

    await box.put('activeLoans', entries);
  }

  Future<void> migrateFromJson() async { //Transfers existing JSON loans into Hive once
    if (box.containsKey('activeLoans')) return; //ensures transfers only happen once

    final jsonStorage = await JSONLoadSave.open();
    final existingLoans = await jsonStorage.read();

    await save(existingLoans);
  }
}