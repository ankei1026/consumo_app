// lib/screens/account_verification.dart
import 'package:flutter/material.dart';
import 'package:consu_mo_app/services/api_service.dart';
import 'package:consu_mo_app/screens/dashboard.dart';
import 'package:consu_mo_app/screens/terms_and_conditions.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class AccountVerification extends StatefulWidget {
  const AccountVerification({super.key});

  @override
  State<AccountVerification> createState() => _AccountVerificationState();
}

class _AccountVerificationState extends State<AccountVerification> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _accountNumberController = TextEditingController();
  final TextEditingController _meterNumberController = TextEditingController();
  
  bool _consumptionChecked = false;
  bool _consentChecked = false;
  bool _isLoading = false;
  
  final ApiService _apiService = ApiService();

  @override
  void dispose() {
    _accountNumberController.dispose();
    _meterNumberController.dispose();
    super.dispose();
  }

  // Validation function for account number
  String? _validateAccountNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter account number';
    }
    
    final trimmed = value.trim();
    
    // Pattern: XXXX-XX-XXX or XXXX-XX-XXXA (with optional letter at end)
    // First part: 4 digits
    // Second part: 2 digits
    // Third part: 3 digits
    // Optional: Single letter at the end (A-Z, a-z)
    final regex = RegExp(r'^\d{4}-\d{2}-\d{3}[A-Za-z]?$');
    
    if (!regex.hasMatch(trimmed)) {
      return 'Invalid format. Use: XXXX-XX-XXX or XXXX-XX-XXXA (e.g., 0021-11-001 or 0021-11-001A)';
    }
    
    return null;
  }

  // Validation function for meter number
  String? _validateMeterNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter meter number';
    }
    
    final trimmed = value.trim();
    
    // Meter number can be numeric or alphanumeric
    if (trimmed.length < 5) {
      return 'Meter number must be at least 5 characters';
    }
    
    // Optional: If meter number should only be numeric
    // final numericRegex = RegExp(r'^\d+$');
    // if (!numericRegex.hasMatch(trimmed)) {
    //   return 'Meter number must contain only numbers';
    // }
    
    return null;
  }

  Future<void> _onNext() async {
    // Validate form
    if (_formKey.currentState?.validate() != true) return;
    
    // Check consent
    if (!_consentChecked) {
      _showSnackBar(
        'Please accept the terms and privacy policy',
        Colors.orange,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Call API to login with meter number and account number
      final consumer = await _apiService.login(
        meterNumber: _meterNumberController.text.trim(),
        accountNumber: _accountNumberController.text.trim(),
      );

      if (mounted) {
        // Update AuthProvider
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        
        // Show success message
        _showSnackBar(
          'Login successful! Welcome ${consumer['name']}',
          Colors.green,
        );

        // Navigate to dashboard with user data
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DashboardScreen(
              accountName: consumer['name'],
              accountNumber: consumer['account_number'],
              meterNumber: _meterNumberController.text.trim(),
              custcode: consumer['custcode'],
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = e.toString();
        errorMessage = errorMessage.replaceAll('Exception: ', '');
        errorMessage = errorMessage.replaceAll('Error: ', '');
        
        _showSnackBar(errorMessage, Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(130),
        child: AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: Colors.transparent,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F5ECD), Color(0xFF3A8DFF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24),
                      ),
                      child: const Icon(
                        Icons.verified_user,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text(
                            'Account Verification',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Step 1 of 1 • Enter your credentials',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    // Info Card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info, color: Colors.blue, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Please enter your Meter Number and Account Number',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Form
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Meter Number Field
                          TextFormField(
                            controller: _meterNumberController,
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: 'Meter Number',
                              hintText: '12345 or ABC123',
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.speed),
                              helperText: 'Enter your water meter number',
                              suffixIcon: _isLoading
                                  ? Container(
                                      width: 20,
                                      height: 20,
                                      margin: const EdgeInsets.all(12),
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : null,
                            ),
                            enabled: !_isLoading,
                            validator: _validateMeterNumber,
                          ),
                          const SizedBox(height: 12),
                          
                          // Account Number Field with flexible validation
                          TextFormField(
                            controller: _accountNumberController,
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              labelText: 'Account Number',
                              hintText: '0021-11-001 or 0021-11-001A',
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.credit_card),
                              helperText: 'Format: XXXX-XX-XXX or XXXX-XX-XXXA',
                              errorMaxLines: 2,
                            ),
                            enabled: !_isLoading,
                            validator: _validateAccountNumber,
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Consumption Alerts Checkbox
                    Row(
                      children: [
                        Checkbox(
                          value: _consumptionChecked,
                          onChanged: _isLoading
                              ? null
                              : (v) => setState(() => _consumptionChecked = v ?? false),
                        ),
                        const Expanded(
                          child: Text(
                            'I want to receive consumption alerts',
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                    
                    // Terms & Conditions Checkbox
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _consentChecked,
                          onChanged: _isLoading
                              ? null
                              : (v) => setState(() => _consentChecked = v ?? false),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: _isLoading
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const TermsAndConditionsScreen(),
                                      ),
                                    );
                                  },
                            child: Text.rich(
                              TextSpan(
                                text: 'I confirm that I have read, fully understood and agreed to the ',
                                style: const TextStyle(fontSize: 12),
                                children: [
                                  TextSpan(
                                    text: 'Terms & Conditions',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.blue.shade700,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                  const TextSpan(text: ' and '),
                                  TextSpan(
                                    text: 'Privacy Policy',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.blue.shade700,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: ' of LGU Cagwait Water District.',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Login Button
                    Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(40),
                              ),
                            ),
                            onPressed: _isLoading ? null : _onNext,
                            child: _isLoading
                                ? const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Text('Verifying...'),
                                    ],
                                  )
                                : const Text(
                                    'Login',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: _isLoading
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const TermsAndConditionsScreen(),
                                    ),
                                  );
                                },
                          child: const Text(
                            'Terms and Conditions • Privacy Policy',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}