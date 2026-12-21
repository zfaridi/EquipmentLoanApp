import 'package:equipment_loan_v1_starter_app/widgets/loan_desk.dart';
import 'package:material_ui/material_ui.dart';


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

