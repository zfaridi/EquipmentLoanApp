import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:material_ui/material_ui.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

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

  Future<void> showPhoto(BuildContext context) async {
    if (loan.photoPath == null) return;

    final directory = await getApplicationDocumentsDirectory();

    final photo = File(
      '${directory.path}/${loan.photoPath}',
    );

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Condition Photo'),

        content: Image.file(
          photo,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Text('Photograph unavailable.');
          },
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
            },
            child: const Text('Close'),
          ),
        ],
      ),
    );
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

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loan.photoPath != null)
              IconButton(
                icon: const Icon(Icons.image_outlined),
                tooltip: 'View condition photo for $itemName',
                onPressed: (){
                  showPhoto(context);
                },
              ),
        
            TextButton(
              onPressed: saving ? null : () => onReturn(loan),
              child: Text('Return', semanticsLabel: 'Return $itemName'),
            ),
          ],
        ),
      ),
    );
  }
}