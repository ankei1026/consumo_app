import 'package:consu_mo_app/screens/account_verification.dart';
import 'package:consu_mo_app/screens/terms_and_conditions.dart';
import 'package:consu_mo_app/screens/dashboard.dart';
import 'package:consu_mo_app/services/api_service.dart';
import 'package:flutter/material.dart';

class Home_screen extends StatefulWidget {
  const Home_screen({super.key, required this.title});

  final String title;

  @override
  State<Home_screen> createState() => _Home_screenState();
}

class _Home_screenState extends State<Home_screen> {
  final ApiService _apiService = ApiService();
  bool _isCheckingSession = true;
  bool _isLoggedIn = false;
  Map<String, String?>? _consumerData;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    try {
      // Check if user is logged in
      final isLoggedIn = await _apiService.isLoggedIn();
      
      if (isLoggedIn) {
        // Get stored consumer data
        final consumerData = await _apiService.getStoredConsumer();
        
        setState(() {
          _isLoggedIn = true;
          _consumerData = consumerData;
          _isCheckingSession = false;
        });
      } else {
        setState(() {
          _isLoggedIn = false;
          _isCheckingSession = false;
        });
      }
    } catch (e) {
      print('Error checking session: $e');
      setState(() {
        _isLoggedIn = false;
        _isCheckingSession = false;
      });
    }
  }

  void _navigateToDashboard() {
    if (_consumerData != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DashboardScreen(
            accountName: _consumerData?['name'] ?? '',
            accountNumber: _consumerData?['account_number'] ?? '',
            mobileNumber: _consumerData?['mobile_number'],
            meterNumber: _consumerData?['meter_number'],
            custcode: _consumerData?['custcode'],
          ),
        ),
      );
    } else {
      // If no consumer data, go to login
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const AccountVerification(),
        ),
      );
    }
  }

  void _navigateToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AccountVerification(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Show loading indicator while checking session
    if (_isCheckingSession) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade800, Colors.blue.shade600],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
                SizedBox(height: 20),
                Text(
                  'Checking session...',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // Background image with a safe fallback if the asset is missing
          Positioned.fill(
            child: Image.asset(
              'assets/backgrounds.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) => Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.grey.shade800, Colors.grey.shade900],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),

          // Semi-transparent overlay to darken image for better text contrast
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.4),
                    Colors.black.withOpacity(0.15),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  flex: 6,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Cagwait logo
                        Image.asset(
                          'assets/cagwait.png',
                          width: 96,
                          height: 96,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 12),
                        // App title
                        Text(
                          'Welcome Consumers!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Welcome text
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32.0),
                          child: Text(
                            "The Consu_mo Mobile App of LGU Cagwait allows you\nto view and monitor latest bill and payments. You need\nyour old billing statement to register and activate your\naccount.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withAlpha(243),
                              fontSize: 14,
                            ),
                          ),
                        ),
                        
                        // Show welcome back message if logged in
                        if (_isLoggedIn && _consumerData != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 24.0),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 32,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Welcome back, ${_consumerData?['name']?.split(' ')[0] ?? 'User'}!',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Account: ${_consumerData?['account_number'] ?? 'N/A'}',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.9),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 24.0,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            side: const BorderSide(color: Colors.green),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(40),
                            ),
                          ),
                          onPressed: () {
                            if (_isLoggedIn) {
                              _navigateToDashboard();
                            } else {
                              _navigateToLogin();
                            }
                          },
                          child: Text(
                            _isLoggedIn ? "GO TO DASHBOARD" : "LET'S GET STARTED",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TermsAndConditionsScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'Terms and Conditions Privacy Policy',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Text(
                    'Developed for MEEDO. All Rights Reserved 2026',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}