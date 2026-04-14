import 'package:flutter/material.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms & Conditions'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'LGU Cagwait Water District Terms & Conditions',
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'By using the Consu_mo Mobile App you agree to comply with the following terms. '
              'Please review them carefully before proceeding.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            _TermsSection(
              title: '1. Account Responsibilities',
              description:
                  'You are responsible for maintaining the confidentiality of your account '
                  'information and for ensuring that any information you provide is truthful and up to date.',
            ),
            _TermsSection(
              title: '2. Use of Services',
              description:
                  'The app allows you to view and monitor your billing statements and payments. '
                  'Any misuse, tampering, or unauthorized access to the system is strictly prohibited.',
            ),
            _TermsSection(
              title: '3. Notifications',
              description:
                  'By enabling notifications, you consent to receive important announcements '
                  'regarding your account, billing cycles, and service advisories.',
            ),
            _TermsSection(
              title: '4. Data Privacy',
              description:
                  'Your personal information is collected solely for consumer verification and account servicing. '
                  'LGU Cagwait Water District will treat your information in accordance with its Privacy Policy.',
            ),
            _TermsSection(
              title: '5. Changes to Terms',
              description:
                  'These terms may be updated from time to time. Continued use of the app after updates '
                  'constitutes acceptance of the revised terms.',
            ),
            const SizedBox(height: 24),
            Text(
              'For questions or concerns, please contact our customer support office.',
              style: textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _TermsSection extends StatelessWidget {
  const _TermsSection({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(description, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

