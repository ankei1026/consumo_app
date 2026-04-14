// // lib/screens/account_linking_and_verification.dart
// import 'package:consu_mo_app/screens/dashboard.dart';
// import 'package:consu_mo_app/screens/terms_and_conditions.dart';
// import 'package:consu_mo_app/services/api_service.dart';
// import 'package:flutter/material.dart';

// class AccountLinkingAndVerification extends StatefulWidget {
//   final String? accountNumber;
//   final String? accountName;
//   final bool consumption;

//   const AccountLinkingAndVerification({
//     super.key,
//     this.accountNumber,
//     this.accountName,
//     this.consumption = false,
//   });

//   @override
//   State<AccountLinkingAndVerification> createState() =>
//       _AccountLinkingAndVerificationState();
// }

// class _AccountLinkingAndVerificationState
//     extends State<AccountLinkingAndVerification> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _accountNumberController =
//       TextEditingController();
//   final TextEditingController _accountNameController = TextEditingController();
//   final TextEditingController _mobileController = TextEditingController();

//   bool _consumptionChecked = false;
//   bool _consentChecked = false;
//   bool _isLoading = false;
  
//   final ApiService _apiService = ApiService();

//   @override
//   void initState() {
//     super.initState();
//     if (widget.accountNumber != null) {
//       _accountNumberController.text = widget.accountNumber!.trim();
//     }
//     if (widget.accountName != null) {
//       _accountNameController.text = widget.accountName!.trim();
//     }
//     _consumptionChecked = widget.consumption;
//   }

//   @override
//   void dispose() {
//     _accountNumberController.dispose();
//     _accountNameController.dispose();
//     _mobileController.dispose();
//     super.dispose();
//   }

//   Future<void> _onSubmit() async {
//     if (_formKey.currentState?.validate() != true) return;
    
//     if (!_consentChecked) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Please accept the terms and privacy policy'),
//           backgroundColor: Colors.orange,
//         ),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       // Update profile with name and mobile number
//       await _apiService.updateProfile(
//         name: _accountNameController.text.trim(),
//         mobileNumber: _mobileController.text.trim(),
//       );

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Account linked successfully!'),
//             backgroundColor: Colors.green,
//           ),
//         );

//         // Navigate to dashboard
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (_) => DashboardScreen(
//               accountName: _accountNameController.text.trim(),
//               accountNumber: _accountNumberController.text.trim(),
//               mobileNumber: _mobileController.text.trim(),
//             ),
//           ),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(e.toString().replaceAll('Exception: ', '')),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(130),
//         child: AppBar(
//           automaticallyImplyLeading: false,
//           elevation: 0,
//           backgroundColor: Colors.transparent,
//           flexibleSpace: Container(
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Color(0xFF0F5ECD), Color(0xFF3A8DFF)],
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//               ),
//               borderRadius: BorderRadius.only(
//                 bottomLeft: Radius.circular(24),
//                 bottomRight: Radius.circular(24),
//               ),
//             ),
//             child: SafeArea(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 8,
//                 ),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     IconButton(
//                       icon: const Icon(Icons.arrow_back, color: Colors.white),
//                       onPressed: () => Navigator.pop(context),
//                     ),
//                     const SizedBox(width: 8),
//                     Container(
//                       width: 46,
//                       height: 46,
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.15),
//                         shape: BoxShape.circle,
//                         border: Border.all(color: Colors.white24),
//                       ),
//                       child: const Icon(
//                         Icons.verified_user,
//                         color: Colors.white,
//                       ),
//                     ),
//                     const SizedBox(width: 14),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: const [
//                           Text(
//                             'Link Your Account',
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 18,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                           SizedBox(height: 4),
//                           Text(
//                             'Complete your profile to continue',
//                             style: TextStyle(
//                               color: Colors.white70,
//                               fontSize: 13,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: SingleChildScrollView(
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const SizedBox(height: 12),
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.green.shade50,
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(color: Colors.green.shade200),
//                       ),
//                       child: const Row(
//                         children: [
//                           Icon(Icons.check_circle, color: Colors.green, size: 20),
//                           SizedBox(width: 8),
//                           Expanded(
//                             child: Text(
//                               'Login successful! Please complete your profile.',
//                               style: TextStyle(fontSize: 13, color: Colors.green),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     Form(
//                       key: _formKey,
//                       child: Column(
//                         children: [
//                           TextFormField(
//                             controller: _accountNumberController,
//                             decoration: const InputDecoration(
//                               labelText: 'Account Number',
//                               border: OutlineInputBorder(),
//                               prefixIcon: Icon(Icons.credit_card),
//                             ),
//                             readOnly: true, // Can't change account number
//                             style: const TextStyle(color: Colors.grey),
//                           ),
//                           const SizedBox(height: 12),
//                           TextFormField(
//                             controller: _accountNameController,
//                             decoration: InputDecoration(
//                               labelText: 'Account Name',
//                               border: const OutlineInputBorder(),
//                               prefixIcon: const Icon(Icons.person),
//                               suffixIcon: _isLoading
//                                   ? Container(
//                                       width: 20,
//                                       height: 20,
//                                       margin: const EdgeInsets.all(12),
//                                       child: const CircularProgressIndicator(
//                                         strokeWidth: 2,
//                                       ),
//                                     )
//                                   : null,
//                             ),
//                             enabled: !_isLoading,
//                             validator: (v) =>
//                                 (v == null || v.trim().isEmpty)
//                                     ? 'Enter account name'
//                                     : null,
//                           ),
//                           const SizedBox(height: 12),
//                           TextFormField(
//                             controller: _mobileController,
//                             keyboardType: TextInputType.phone,
//                             decoration: const InputDecoration(
//                               labelText: 'Mobile Number',
//                               border: OutlineInputBorder(),
//                               prefixIcon: Icon(Icons.phone),
//                             ),
//                             enabled: !_isLoading,
//                             validator: (v) {
//                               if (v == null || v.trim().isEmpty) {
//                                 return 'Enter mobile number';
//                               }
//                               final digits = v.replaceAll(
//                                 RegExp(r'[^0-9]'),
//                                 '',
//                               );
//                               if (digits.length < 10) {
//                                 return 'Enter a valid 10-digit mobile number';
//                               }
//                               return null;
//                             },
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     Row(
//                       children: [
//                         Checkbox(
//                           value: _consumptionChecked,
//                           onChanged: _isLoading
//                               ? null
//                               : (v) => setState(
//                                     () => _consumptionChecked = v ?? false,
//                                   ),
//                         ),
//                         const Expanded(
//                           child: Text(
//                             'I want to receive consumption alerts',
//                             style: TextStyle(fontSize: 14),
//                           ),
//                         ),
//                       ],
//                     ),
//                     Row(
//                       children: [
//                         Checkbox(
//                           value: _consentChecked,
//                           onChanged: _isLoading
//                               ? null
//                               : (v) => setState(
//                                     () => _consentChecked = v ?? false,
//                                   ),
//                         ),
//                         Expanded(
//                           child: GestureDetector(
//                             onTap: _isLoading
//                                 ? null
//                                 : () => Navigator.push(
//                                       context,
//                                       MaterialPageRoute(
//                                         builder: (_) =>
//                                             const TermsAndConditionsScreen(),
//                                       ),
//                                     ),
//                             child: Text.rich(
//                               TextSpan(
//                                 text:
//                                     'I confirm that I have read, fully understood and agreed to the ',
//                                 style: const TextStyle(fontSize: 12),
//                                 children: [
//                                   TextSpan(
//                                     text: 'Terms & Conditions',
//                                     style: TextStyle(
//                                       fontSize: 12,
//                                       color: Colors.blue.shade700,
//                                       fontWeight: FontWeight.bold,
//                                       decoration: TextDecoration.underline,
//                                     ),
//                                   ),
//                                   const TextSpan(text: ' and '),
//                                   TextSpan(
//                                     text: 'Privacy Policy',
//                                     style: TextStyle(
//                                       fontSize: 12,
//                                       color: Colors.blue.shade700,
//                                       fontWeight: FontWeight.bold,
//                                       decoration: TextDecoration.underline,
//                                     ),
//                                   ),
//                                   const TextSpan(
//                                     text: ' of LGU Cagwait Water District.',
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 20),
//                     SizedBox(
//                       width: double.infinity,
//                       height: 48,
//                       child: ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.green,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(40),
//                           ),
//                         ),
//                         onPressed: _isLoading ? null : _onSubmit,
//                         child: _isLoading
//                             ? const Row(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   SizedBox(
//                                     width: 20,
//                                     height: 20,
//                                     child: CircularProgressIndicator(
//                                       strokeWidth: 2,
//                                       color: Colors.white,
//                                     ),
//                                   ),
//                                   SizedBox(width: 12),
//                                   Text('Linking...'),
//                                 ],
//                               )
//                             : const Text(
//                                 'COMPLETE & CONTINUE',
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     Center(
//                       child: Text(
//                         '© 2026 Consumo. All rights reserved.',
//                         style: TextStyle(color: Colors.grey[600], fontSize: 12),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }