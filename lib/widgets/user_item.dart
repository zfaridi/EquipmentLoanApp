import 'package:equipment_loan_v1_starter_app/model/user.dart';
import 'package:material_ui/material_ui.dart';

class UserItem extends StatelessWidget {
  final User user;

  const UserItem({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.person_outline),

        title: Text(user.fullName),

        subtitle: Text(
          '${user.email}\n${user.userType}',
        ),

        isThreeLine: true, //allows the card to acommodate the name, email and user type
      ),
    );
  }
}