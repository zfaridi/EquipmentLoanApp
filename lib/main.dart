import 'package:equipment_loan_v1_starter_app/json_functions/json_load_save.dart';
import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:material_ui/material_ui.dart';

var equipment = <String, String>{
  'ACM-01': 'Action Camera',
  'TRI-01': 'Travel tripod',
  'MIC-01': 'Shure microphone',
  'LPT-01': 'Dell Laptop',
  'AUD-01': 'Audio recorder',
  'GIM-01': 'Handheld gimbal',
};

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

   @override
      State<MainApp> createState() {
        return _MainAppState();
      }
}

class _MainAppState extends State<MainApp> {
  ThemeMode themeMode = ThemeMode.dark;

  void changeTheme(ThemeMode mode) {
    setState(() {
      themeMode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MCAST Equipment Loan Administration',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.light, // light theme base on the colour seed deepPurple
      ),

      darkTheme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.dark,
      ),

      themeMode: themeMode,
       
      home: LoanDesk(
        themeMode: themeMode,
        changeTheme: changeTheme,
      ),
    );
  }
}

class LoanDesk extends StatefulWidget {
  final ThemeMode themeMode;
  final Function(ThemeMode) changeTheme;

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
  var largeCatalogue = true;

  int screen = 0;
  JSONLoadSave? jsonLoadSave;
  bool saving = false;
  List<Loan> loans = [];

  @override
  void initState() {
    super.initState();
    load();

    if (largeCatalogue) {
      equipment.addAll({
        for (var i = 1; i <= 200; i++) 'KIT-$i': 'Media kit $i',
      });
    }
  }

  Future<void> load() async {
    try {
      final openedJSON = await JSONLoadSave.open();
      final savedLoans = await openedJSON.read();
      if (!mounted) return;
      setState(() {
        jsonLoadSave = openedJSON;
        print(savedLoans);
        loans = savedLoans;
      });
    } catch (e) {
      print('Error saving loans: $e');

      if (!mounted) return;
      //setState(() => loadError = 'Could not open saved loans.');
    }
  }

  Future<void> save(List<Loan> updated) async {
    if (jsonLoadSave == null || saving) return;

    setState(() => saving = true);

    try {
      await jsonLoadSave!.write(updated);

      if (!mounted) return;

      setState(() {
        loans = updated;
      });

      print('Successfully saved ${loans.length} loans');
    } catch (e) {
      print('Error saving loans: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the change. Try again.')),
      );
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> borrow(String itemId) async {
    // if (saving || isOnLoan(itemId)) return;
    final borrowedDateTime = DateTime.now();
    final loan = Loan(
      itemId: itemId,
      borrowedDateTime: borrowedDateTime,
      dueDateTime: borrowedDateTime.add(const Duration(hours: 48)),
    );
    await save([...loans, loan]);
  }

  bool isOnLoan(String itemId) => loans.any((loan) => loan.itemId == itemId);

  Future<void> returnLoan(Loan loan) async {
    if (saving) return;
    await save(loans.where((entry) => entry.itemId != loan.itemId).toList());
  }

  Widget buildCatalogue() {
    // Convert the map entries to a list once before building
    final entries = equipment.entries.toList();

    return ListView.builder(
      padding: EdgeInsets.all(12),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        var item = entries[index];
        return Card(
          child: ListTile(
            title: Text(item.value),

            subtitle: Text(
              '${item.key} · ${isOnLoan(item.key) ? 'On loan' : 'Available'}',
            ),

            trailing: TextButton(
              onPressed: saving || jsonLoadSave == null || isOnLoan(item.key)
                  ? null
                  : () => borrow(item.key),
              child: const Text('Borrow'),
            ),
          ),
        );
      },
    );
  }

  Widget buildLoans() {
    // Convert the map entries to a list once before building

    if (loans.isEmpty) return const Center(child: Text('No active loans'));
    return ListView.builder(
      itemCount: loans.length,
      padding: const EdgeInsets.all(12),
      itemBuilder: (context, index) {
        var loan = loans[index];
        return Card(
          child: ListTile(
            title: Text(equipment[loan.itemId] ?? loan.itemId),
            subtitle: Text('Due ${formatDueTime(loan.dueDateTime)}'),
            trailing: TextButton(
              onPressed: saving ? null : () => returnLoan(loan),
              child: const Text('Return'),
            ),
          ),
        );
      },
    );
  }

  Widget buildDrawer() {
    return Drawer(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              ListTile(
                title: const Text(
                  'Menu',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),

              const SizedBox(height: 12),

              ListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: const Text('Catalogue'),
                selected: screen == 0,
                selectedTileColor:
                    Theme.of(context).colorScheme.secondaryContainer,
                shape: const StadiumBorder(),
                onTap: () {
                  setState(() {
                    screen = 0;
                  });
                  Navigator.pop(context);
                },
              ),

              ListTile(
                leading: const Icon(Icons.swap_horiz),
                title: const Text('Loans'),
                selected: screen == 1,
                selectedTileColor:
                    Theme.of(context).colorScheme.secondaryContainer,
                shape: const StadiumBorder(),
                onTap: () {
                  setState(() {
                    screen = 1;
                  });
                  Navigator.pop(context);
                },
              ),

              ListTile(
                leading: const Icon(Icons.people_outline),
                title: const Text('Users'),
                selected: screen == 2,
                selectedTileColor:
                    Theme.of(context).colorScheme.secondaryContainer,
                shape: const StadiumBorder(),
                onTap: () {
                  setState(() {
                    screen = 2;
                  });
                  Navigator.pop(context);
                },
              ),
              const Spacer(),

              const Divider(),

              const SizedBox(height: 12),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Theme'),
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<ThemeMode>(
                initialValue: widget.themeMode,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),

                items: const [
                  DropdownMenuItem(
                    value: ThemeMode.light,
                    child: Row(
                      children: [
                        Icon(Icons.light_mode_outlined),
                        SizedBox(width: 10),
                        Text('Light'),
                      ],
                    ),
                  ),

                  DropdownMenuItem(
                    value: ThemeMode.dark,
                    child: Row(
                      children: [
                        Icon(Icons.dark_mode_outlined),
                        SizedBox(width: 10),
                        Text('Dark'),
                      ],
                    ),
                  ),
                ],

                onChanged: (value) {
                  if (value != null) {
                    widget.changeTheme(value);
                  }
                },
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Catalogue · Version 2', 'Loans', 'Users'];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[screen]),
        centerTitle: true,
      ),

      drawer: buildDrawer(),

      body: screen == 0
          ? buildCatalogue()
          : screen == 1
              ? buildLoans()
              : const Center(child: Text('Users')),
    );
  }

  String formatDueTime(DateTime dt) {
    final formats = MaterialLocalizations.of(context);
    final date = formats.formatMediumDate(dt);
    final time = formats.formatTimeOfDay(TimeOfDay.fromDateTime(dt));
    return '$date at $time';
  }
}
