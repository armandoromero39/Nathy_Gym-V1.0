import 'package:flutter/material.dart';
import 'database/app_database.dart';
import 'screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa la base de datos antes de arrancar la app
  await AppDatabase.database;

  runApp(GimnasioApp());
}

class GimnasioApp extends StatelessWidget {
  const GimnasioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gimnasio App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color.fromARGB(255, 248, 212, 239),
      ),
      home: DashboardScreen(), // ← Tu pantalla inicial real
    );
  }
}
