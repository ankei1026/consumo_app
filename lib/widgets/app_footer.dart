import 'package:flutter/material.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(color: const Color(0xFF2878F0)),
        child: Center(
          child: Text(
            '© 2026 ConsuMo. All rights reserved.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
