import 'package:equipment_loan_v1_starter_app/model/user.dart';
import 'package:equipment_loan_v1_starter_app/widgets/users/user_item.dart';
import 'package:material_ui/material_ui.dart';

class UserList extends StatelessWidget {
  final List<User> users;
  final void Function(User user) onEditUser;
  final void Function(User user) onDeleteUser;

  const UserList({
    super.key,
    required this.users,
    required this.onEditUser,
    required this.onDeleteUser,
  });

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return const Center(
        child: Text('No registered users'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: users.length,

      itemBuilder: (context, index) {
        return UserItem(
          user: users[index],
          onEditUser: onEditUser,
          onDeleteUser: onDeleteUser,
        );
      },
    );
  }
}