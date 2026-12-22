import 'package:equipment_loan_v1_starter_app/model/user.dart';
import 'package:material_ui/material_ui.dart';

class NewUser extends StatefulWidget {
  final void Function(User user) onSaveUser;
  final User? user;

  const NewUser({
    super.key,
    required this.onSaveUser,
    this.user,
  });

  @override
  State<NewUser> createState() {
    return _NewUserState();
  }
}

class _NewUserState extends State<NewUser> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();

  String _selectedUserType = 'Student';

  @override
  void initState() {
    super.initState();

    if (widget.user != null) {
      _firstNameController.text = widget.user!.firstName;
      _lastNameController.text = widget.user!.lastName;
      _emailController.text = widget.user!.email;
      _selectedUserType = widget.user!.userType;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submitUserData() {
    final email = _emailController.text.trim();

    final emailValid = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email);

    if (_firstNameController.text.trim().isEmpty ||
      _lastNameController.text.trim().isEmpty ||
      !emailValid) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Invalid Input'),
        content: const Text(
          'Please enter a first name, last name and valid email address.',
        ),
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

    final User user;

    if (widget.user == null) {
      user = User(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: email,
        userType: _selectedUserType,
      );
    } else {
      user = User.load(
        userId: widget.user!.userId,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: email,
        userType: _selectedUserType,
      );
    }

    widget.onSaveUser(user);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(context).viewInsets.bottom + 16,
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _firstNameController,
              maxLength: 50,
              decoration: const InputDecoration(
                label: Text('First Name'),
              ),
            ),

            TextField(
              controller: _lastNameController,
              maxLength: 50,
              decoration: const InputDecoration(
                label: Text('Last Name'),
              ),
            ),

            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                label: Text('Email'),
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                DropdownButton<String>(
                  value: _selectedUserType,

                  items: const [
                    DropdownMenuItem(
                      value: 'Student',
                      child: Text('Student'),
                    ),
                    DropdownMenuItem(
                      value: 'Lecturer',
                      child: Text('Lecturer'),
                    ),
                  ],

                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      _selectedUserType = value;
                    });
                  },
                ),

                const Spacer(),

                ElevatedButton(
                  onPressed: _submitUserData,
                  child: Text(
                    widget.user == null ? 'Add User' : 'Update User'
                    ),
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
      ),
    );
  }
}