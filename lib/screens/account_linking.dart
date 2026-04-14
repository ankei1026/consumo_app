// import 'package:consu_mo_app/screens/dashboard.dart';
// import 'package:flutter/material.dart';

// class AccountLinking extends StatefulWidget {
//   final String? accountNumber;
//   final String? accountName;
//   final bool consumption;

//   const AccountLinking({
//     super.key,
//     this.accountNumber,
//     this.accountName,
//     this.consumption = false,
//   });

//   @override
//   State<AccountLinking> createState() => _AccountLinkingState();
// }

// class _AccountLinkingState extends State<AccountLinking> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _mobileController = TextEditingController();

//   @override
//   void dispose() {
//     _mobileController.dispose();
//     super.dispose();
//   }

//   @override
//   void initState() {
//     super.initState();
//     // If you want to prefill email/mobile from passed account data, do it here.
//   }

//   void _onLogin() {
//     if (_formKey.currentState?.validate() != true) return;
//     final sanitizedName = (widget.accountName ?? '').trim();
//     final sanitizedNumber = (widget.accountNumber ?? '').trim();
//     final mobile = _mobileController.text.trim();

//     // Directly navigate to Dashboard; replace current flow (no OTP)
//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(
//         builder:
//             (_) => DashboardScreen(
//               accountName:
//                   sanitizedName.isNotEmpty ? sanitizedName : 'Unnamed Consumer',
//               accountNumber:
//                   sanitizedNumber.isNotEmpty ? sanitizedNumber : 'N/A',
//               mobileNumber: mobile,
//             ),
//       ),
//     );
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
//                       child: const Icon(Icons.link, color: Colors.white),
//                     ),
//                     const SizedBox(width: 14),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: const [
//                           Text(
//                             'Account Linking',
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 18,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                           SizedBox(height: 4),
//                           Text(
//                             'Step 2 of 2 • Enter mobile number',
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
//             child: Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: SingleChildScrollView(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const SizedBox(height: 12),
//                     const Text(
//                       'Please provide your mobile number to link your account',
//                       style: TextStyle(fontSize: 13),
//                     ),
//                     const SizedBox(height: 16),
//                     Form(
//                       key: _formKey,
//                       child: Column(
//                         children: [
//                           TextFormField(
//                             controller: _mobileController,
//                             keyboardType: TextInputType.phone,
//                             decoration: const InputDecoration(
//                               labelText: 'Mobile Number',
//                               border: OutlineInputBorder(),
//                             ),
//                             validator: (v) {
//                               if (v == null || v.trim().isEmpty) {
//                                 return 'Enter mobile number';
//                               }
//                               final digits = v.replaceAll(
//                                 RegExp(r'[^0-9]'),
//                                 '',
//                               );
//                               if (digits.length < 9) {
//                                 return 'Enter a valid mobile number';
//                               }
//                               return null;
//                             },
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     // Show passed account details (if any)
//                     if (widget.accountNumber != null ||
//                         widget.accountName != null)
//                       Center(
//                         child: Card(
//                           color: Colors.grey[100],
//                           child: Padding(
//                             padding: const EdgeInsets.all(12.0),
//                             child: Column(
//                               mainAxisSize: MainAxisSize.min,
//                               crossAxisAlignment: CrossAxisAlignment.center,
//                               children: [
//                                 if (widget.accountNumber != null)
//                                   Text(
//                                     'Account Number: ${widget.accountNumber}',
//                                     textAlign: TextAlign.center,
//                                     style: const TextStyle(
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                 if (widget.accountName != null)
//                                   Text(
//                                     'Account Name: ${widget.accountName}',
//                                     textAlign: TextAlign.center,
//                                     style: const TextStyle(
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                 if (widget.consumption)
//                                   const Text(
//                                     'Consumer: yes',
//                                     textAlign: TextAlign.center,
//                                   ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     SizedBox(height: 20),
//                     SizedBox(
//                       width: double.infinity,
//                       height: 48,
//                       child: ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.green,
//                           side: BorderSide(color: Colors.green),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(40),
//                           ),
//                         ),
//                         onPressed: _onLogin,
//                         child: const Text(
//                           'LOGIN',
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 5),
//                     Center(
//                       child: Text(
//                         '© 2025 Consu_Mo. All rights reserved.',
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
