import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'page/dashboard.dart';
import 'page/login.dart';
import 'page/splashscreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calma Café',
      theme: ThemeData(
        primarySwatch: Colors.brown,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/login/admin': (context) => LoginPage(role: 'admin'),
        '/login/cashier': (context) => LoginPage(role: 'cashier'),
        '/dashboard/admin': (context) => DashboardPage(role: 'admin'),
        '/dashboard/cashier': (context) => DashboardPage(role: 'cashier'),
      },
    );
  }
}
