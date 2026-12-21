import 'package:equipment_loan_v1_starter_app/model/user.dart';
import 'package:material_ui/material_ui.dart';

class UserItem extends StatelessWidget {
  final User user;
  final void Function(User user) onEditUser;

  const UserItem({
    super.key,
    required this.user,
    required this.onEditUser,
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

        trailing: IconButton(
          icon: const Icon(Icons.edit),
          tooltip: 'Edit User',
          onPressed: () {
            onEditUser(user); //Edit Callback
          },
        ),
      ),
    );
  }
}