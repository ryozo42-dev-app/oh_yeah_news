import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase.dart';
import 'pages/login_page.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Oh Yeah News',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF5F1EB),
        fontFamily: 'SF Pro Display',
      ),
      home: const LoginPage(),
    );

  }
}