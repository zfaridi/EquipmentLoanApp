import 'package:equipment_loan_v1_starter_app/model/user.dart';
import 'package:material_ui/material_ui.dart';

class NewLoan extends StatefulWidget {
  final List<User> users;
  final String itemName;
  final void Function(String userId) onBorrow;

  const NewLoan({
    super.key,
    required this.users,
    required this.itemName,
    required this.onBorrow,
  });

  @override
  State<NewLoan> createState() {
    return _NewLoanState();
  }
}

class _NewLoanState extends State<NewLoan> {
  String? _selectedUserId;

  void _submitLoan() {
    if (_selectedUserId == null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Invalid Input'),
          content: const Text('Please select a borrower.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    widget.onBorrow(_selectedUserId!);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),

      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Borrow ${widget.itemName}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          DropdownButton<String>(
            value: _selectedUserId,
            hint: const Text('Select Borrower'),
            isExpanded: true,

            items: widget.users.map((user) {
              return DropdownMenuItem(
                value: user.userId,
                child: Text('${user.fullName} · ${user.email}'),
              );
            }).toList(),

            onChanged: (value) {
              setState(() {
                _selectedUserId = value;
              });
            },
          ),

          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton(
                onPressed: _submitLoan,
                child: const Text('Borrow'),
              ),

              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Cancel'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}