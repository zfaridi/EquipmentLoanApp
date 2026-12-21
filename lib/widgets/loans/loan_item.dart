import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:material_ui/material_ui.dart';

class LoanItem extends StatelessWidget {
  final Loan loan;
  final String itemName;
  final String borrowerName;
  final bool saving;
  final void Function(Loan) onReturn;

  const LoanItem({
    super.key,
    required this.loan,
    required this.itemName,
    required this.borrowerName,
    required this.saving,
    required this.onReturn,
  });

  String formatDueTime(BuildContext context, DateTime dt) {
    final formats = MaterialLocalizations.of(context);
    final date = formats.formatMediumDate(dt);
    final time = formats.formatTimeOfDay(TimeOfDay.fromDateTime(dt));
    return '$date at $time';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(itemName),

        subtitle: Text(
          'Borrower: $borrowerName\n'
          'Due ${formatDueTime(context, loan.dueDateTime)}',
        ),

        isThreeLine: true,

        trailing: TextButton(
          onPressed: saving ? null : () => onReturn(loan),
          child: const Text('Return'),
        ),
      ),
    );
  }
}