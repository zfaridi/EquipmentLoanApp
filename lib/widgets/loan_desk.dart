import 'package:equipment_loan_v1_starter_app/hive_functions/loan_load_save.dart';
import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:equipment_loan_v1_starter_app/widgets/nav_menu.dart';
import 'package:equipment_loan_v1_starter_app/widgets/catalogue/catalogue_list.dart';
import 'package:equipment_loan_v1_starter_app/widgets/loans/loan_list.dart';
import 'package:equipment_loan_v1_starter_app/model/user.dart';
import 'package:equipment_loan_v1_starter_app/widgets/users/user_list.dart';
import 'package:equipment_loan_v1_starter_app/widgets/users/new_user.dart';
import 'package:equipment_loan_v1_starter_app/hive_functions/user_load_save.dart';
import 'package:equipment_loan_v1_starter_app/widgets/loans/new_loan.dart';
import 'package:material_ui/material_ui.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:equipment_loan_v1_starter_app/notifications/notification_service.dart';
import 'package:equipment_loan_v1_starter_app/analytics/analytics_service.dart';

var equipment = <String, String>{
  'ACM-01': 'Action Camera',
  'TRI-01': 'Travel tripod',
  'MIC-01': 'Shure microphone',
  'LPT-01': 'Dell Laptop',
  'AUD-01': 'Audio recorder',
  'GIM-01': 'Handheld gimbal',
};

class LoanDesk extends StatefulWidget {
  final ThemeMode themeMode;
  final void Function(ThemeMode) changeTheme;

  const LoanDesk({
    super.key,
    required this.themeMode,
    required this.changeTheme,
    });

  @override
  State<LoanDesk> createState() {
    return _LoanDeskState();
  }
}

class _LoanDeskState extends State<LoanDesk> {
  //switch to generate 200 entries for profiling and testing
  var largeCatalogue = false;

  int screen = 0;
  final LoanLoadSave loanLoadSave = LoanLoadSave();
  bool storageReady = false;
  bool saving = false;
  List<Loan> loans = [];

  List<User> users = [];

  final UserLoadSave userLoadSave = UserLoadSave();

  Future<void> _saveUser(User user) async {
    try {
      await userLoadSave.save(user); //calls save from user_load_save.dart

      if (!mounted) return; //checks if widget is still part of widget tree

      setState(() {
        users = userLoadSave.read();
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save user.'),
        ),
      );
    }
  }

  void _deleteUser(User user) {
    if (!storageReady || saving) return;

    if (getActiveLoanCount(user.userId) > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cannot delete a user with active loans.',
          ),
        ),
      );
      return;
    }

    showDialog( //open confirmation dialog
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete User'),

        content: Text(
          'Are you sure you want to delete ${user.fullName}?',
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
            },
            child: const Text('Cancel'),
          ),

          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);

              try {
                await userLoadSave.delete(user); //calls delete fun from user_load_save.dart

                if (!mounted) return;

                setState(() {
                  users = userLoadSave.read();
                });
              } catch (e) {
                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Could not delete user.'),
                  ),
                );
              }
            },
            child: Text(
              'Delete',
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  //Both functions open the same form but pass different callback functions (one is adding a user and one is editing a user)
  void openAddUserOverlay() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => NewUser(
        onSaveUser: _saveUser,
      ),
    );
  }

  void openEditUserOverlay(User user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => NewUser(
        user: user,
        onSaveUser: _saveUser,
      ),
    );
  }

  void changeScreen(int selectedScreen) {
    setState(() {
      screen = selectedScreen;
    });
  }

  @override
  void initState() {
    super.initState();
    load();

    users = userLoadSave.read();

    if (largeCatalogue) {
      equipment.addAll({
        for (var i = 1; i <= 200; i++) 'KIT-$i': 'Media kit $i',
      });
    }
  }

  Future<void> load() async {
    try {
      await loanLoadSave.migrateFromJson();
      final savedLoans = loanLoadSave.read();

      if (!mounted) return;

      setState(() {
        loans = savedLoans;
        storageReady = true;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not load saved loans.'),
      ),
    );
    }
  }

  Future<bool> save(List<Loan> updated) async {
    if (!storageReady || saving) return false;

    setState(() => saving = true);

    try {
      await loanLoadSave.save(updated);

      if (mounted){
        setState(() {
          loans = updated;
        });
      }
      return true;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save the change. Try Again'),
            ),
        );
      }

      return false;
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> borrow(String itemId, String userId, File? photo) async {
    if (!storageReady || saving || isOnLoan(itemId)) return;

    if (!users.any((user) => user.userId == userId)) return;

    if (getActiveLoanCount(userId) >= 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This user has reached the maximum of 2 active loans.',
          ),
        ),
      );
      return;
    }

    String? photoPath;

    if (photo != null){
      setState (() => saving = true);

      try {
        photoPath = await savePhoto(photo);
      } catch (e){
        if(!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save the photograph.'),
            ),
        );
        return;
      } finally {
        if (mounted) {
          setState(() => saving = false);
        }
      }
    }

    if(!mounted) return;

    final borrowedDateTime = DateTime.now();

    final loan = Loan(
      itemId: itemId,
      userId: userId,
      borrowedDateTime: borrowedDateTime,
      dueDateTime: borrowedDateTime.add(
        const Duration(hours: 48),
      ),
      photoPath: photoPath,
    );
    final saved = await save([...loans, loan]);

    if (!saved) return;

    await AnalyticsService.equipmentBorrowed(itemId);

    try {
      final allowed = await NotificationService.requestPermissions();

      if (!allowed) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Loan saved, but reminder permissions were denied.',
            ),
          ),
        );
        return;
      }

      if (!mounted || !loans.any((entry) => entry.loanId == loan.loanId)) {
        return;
      }

      await NotificationService.scheduleReminder(
        loan,
        equipment[itemId] ?? itemId,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Loan saved, but the reminder could not be scheduled.',
          ),
        ),
      );
    }
  }

  void openNewLoanOverlay(String itemId) {
    if (users.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please register a user first.'),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => NewLoan(
        users: users,
        itemName: equipment[itemId] ?? itemId,
        onBorrow: (userId, photo) {
          borrow(itemId, userId, photo);
        },
      ),
    );
  }

  bool isOnLoan(String itemId) => loans.any((loan) => loan.itemId == itemId);

  Future<void> returnLoan(Loan loan) async {
    if (saving) return;

    final saved = await save(
      loans.where(
        (entry) => entry.loanId != loan.loanId,
      ).toList(),
    );

    if (!saved) return;

    await AnalyticsService.equipmentReturned(loan.itemId); 

    try {
      await NotificationService.cancelReminder(loan);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Equipment returned, but the reminder could not be cancelled.',
          ),
        ),
      );
    }
  }

  int getActiveLoanCount(String userId) {
    return loans.where((loan) => loan.userId == userId).length; //filters finds and counts loans belonging to the selected user
  }

  Future<String> savePhoto(File photo) async {
    final directory = await getApplicationDocumentsDirectory(); //retrieves app storage directory

    final fileName = '${const Uuid().v4()}.jpg';

    await photo.copy('${directory.path}/$fileName'); //copies photo into storage

    return fileName;
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Catalogue', 'Loans', 'Users'];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[screen]),
        centerTitle: true,

        actions: [
          if (screen == 2)
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Add User',
              onPressed: openAddUserOverlay,
            ),
        ],
      ),

      drawer: NavMenu(
        screen: screen,
        changeScreen: changeScreen,
        themeMode: widget.themeMode,
        changeTheme: widget.changeTheme,
      ),

      body: screen == 0
          ? CatalogueList(
            equipment: equipment,
            isOnLoan: isOnLoan,
            saving: saving,
            storageReady: storageReady,
            onBorrow: openNewLoanOverlay,
          )
          : screen == 1
              ? LoanList(
                loans: loans,
                equipment: equipment,
                users: users,
                saving: saving,
                onReturn: returnLoan,
              )
              : UserList(
                users: users,
                onEditUser: openEditUserOverlay,
                onDeleteUser: _deleteUser,
                ),
    );
  }
}
