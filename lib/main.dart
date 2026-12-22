import 'package:equipment_loan_v1_starter_app/widgets/loan_desk.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:equipment_loan_v1_starter_app/notifications/notification_service.dart';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:equipment_loan_v1_starter_app/firebase_options.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); 

  await Hive.initFlutter(); //initialise hive db storage
  await Hive.openBox('users'); //open or create storage for users
  await Hive.openBox('loans'); 

  await NotificationService.initialise();

  if (Platform.isAndroid) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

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

