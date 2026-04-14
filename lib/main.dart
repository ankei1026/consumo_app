import 'package:consu_mo_app/providers/auth_provider.dart';
import 'package:consu_mo_app/screens/account_verification.dart';
import 'package:consu_mo_app/screens/dashboard.dart';
import 'package:consu_mo_app/screens/home.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'ConsuMo App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2B6CB0)),
          useMaterial3: true,
        ),
        // Set initial route to splash screen
        initialRoute: '/',
        routes: {
          '/': (context) => const Home_screen(title: 'ConsuMo App'),
          '/login': (context) => const AccountVerification(),
          '/dashboard': (context) => const DashboardScreen(
            accountName: '',
            accountNumber: '',
          ),
        },
        
      ),
    );
  }
}