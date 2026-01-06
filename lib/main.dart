import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'views/login_page.dart';
import 'views/cart_page.dart';
import 'views/my_invoices_page.dart';
import 'views/main_navigation.dart'; // ✅ THÊM

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hh DRESS UP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFFF5F8),
        primaryColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color.fromARGB(255, 238, 237, 237),
          foregroundColor: Colors.black,
          elevation: 0,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
      ),

      // ❗ GIỮ NGUYÊN
      initialRoute: '/home',

      // ❗ GIỮ ROUTES – CHỈ ĐỔI WIDGET CỦA /home
      routes: {
        '/login': (_) => LoginPage(),

        // 🔥 THAY HomePage → MainNavigation
        '/home': (_) => const MainNavigation(),

        '/cart': (_) => const CartPage(),
        '/my-invoices': (_) => const MyInvoicesPage(),
      },
    );
  }
}
