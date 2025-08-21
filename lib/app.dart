import 'package:expense_tracker/auth/auth_gate.dart';
import 'package:expense_tracker/views/about_app.dart';
import 'package:expense_tracker/views/add_transaction_page.dart';
import 'package:expense_tracker/views/home_page.dart';
import 'package:expense_tracker/views/login_page.dart';
import 'package:expense_tracker/views/sign_up.dart';
import 'package:expense_tracker/views/splash_page.dart';
import 'package:flutter/material.dart';

class ExpenseTracker extends StatelessWidget {
  const ExpenseTracker({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: ThemeData(
        appBarTheme: AppBarTheme(color: Colors.white),
        scaffoldBackgroundColor: Colors.white,
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => SplashPage(),
        '/auth': (context) => AuthGate(),
        '/login': (context) => LoginPage(),
        '/signup': (context) => SignUp(),
        '/home': (context) => HomePage(),
        '/about': (context) => AboutApp(),
        'add-transaction': (context) => AddTransactionPage(),
      },
    );
  }
}
