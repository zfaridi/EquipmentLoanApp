import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:equipment_loan_v1_starter_app/widgets/loans/loan_item.dart';
import 'package:material_ui/material_ui.dart';

class LoanList extends StatelessWidget {
  final List<Loan> loans;
  final Map<String, String> equipment;
  final bool saving;
  final void Function(Loan) onReturn;

  const LoanList({
    super.key,
    required this.loans,
    required this.equipment,
    required this.saving,
    required this.onReturn,
  });

  @override
  Widget build(BuildContext context) {
    if (loans.isEmpty) {
      return const Center(
        child: Text('No active loans'),
      );
    }

    return ListView.builder(
      itemCount: loans.length,
      padding: const EdgeInsets.all(12),

      itemBuilder: (context, index) {
        final loan = loans[index];

        return LoanItem(
          loan: loan,
          itemName: equipment[loan.itemId] ?? loan.itemId,
          saving: saving,
          onReturn: onReturn,
        );
      },
    );
  }
}