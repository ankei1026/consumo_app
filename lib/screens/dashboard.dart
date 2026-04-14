// lib/screens/dashboard_screen.dart
import 'package:consu_mo_app/screens/view_customersupport.dart';
import 'package:consu_mo_app/screens/view_reports.dart';
import 'package:flutter/material.dart';
import 'package:consu_mo_app/screens/report_leakage.dart';
import 'package:consu_mo_app/screens/view_bill.dart';
import 'package:consu_mo_app/screens/customer_support.dart';
import 'profile_screen.dart';
import 'package:consu_mo_app/services/api_service.dart';
import 'package:consu_mo_app/widgets/navigation_bar.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.accountName,
    required this.accountNumber,
    this.mobileNumber,
    this.meterNumber,
    this.custcode,
  });

  final String accountName;
  final String accountNumber;
  final String? mobileNumber;
  final String? meterNumber;
  final String? custcode;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _apiService = ApiService();

  // Data from API
  List<dynamic> _advisories = [];
  List<WaterConsumption> _waterConsumptions = [];
  Map<String, dynamic> _dashboardData = {};
  Map<String, dynamic> _consumptionStats = {};
  Map<String, dynamic> _consumptionTrends = {};

  bool _isLoading = true;
  bool _isRefreshing = false;
  bool _isLoadingConsumptions = true;
  bool _isLoadingStats = true;
  bool _isLoadingTrends = true;
  String? _error;
  int _currentIndex = 0;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    await Future.wait([
      _fetchAdvisories(),
      _fetchDashboardData(),
      _fetchWaterConsumptions(),
      _fetchConsumptionStats(),
      _fetchConsumptionTrends(),
    ]);
  }

  Future<void> _fetchAdvisories() async {
    try {
      final advisories = await _apiService.getAdvisories();
      setState(() {
        _advisories = advisories;
        _isLoading = false;
        _isRefreshing = false;
        _error = null;
      });
    } catch (e) {
      print('Error fetching advisories: $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
        _isRefreshing = false;
      });
    }
  }

  Future<void> _fetchDashboardData() async {
    try {
      final data = await _apiService.getDashboard();
      setState(() {
        _dashboardData = data;
      });
    } catch (e) {
      print('Error fetching dashboard data: $e');
    }
  }

  Future<void> _fetchWaterConsumptions() async {
    try {
      final data = await _apiService.getWaterConsumptions();
      setState(() {
        _waterConsumptions =
            (data['data']['consumptions'] as List)
                .map((item) => WaterConsumption.fromJson(item))
                .toList();
        _isLoadingConsumptions = false;
      });
    } catch (e) {
      print('Error fetching water consumptions: $e');
      setState(() {
        _isLoadingConsumptions = false;
      });
    }
  }

  Future<void> _fetchConsumptionStats() async {
    try {
      final data = await _apiService.getConsumptionStats();
      setState(() {
        _consumptionStats = data['data'];
        _isLoadingStats = false;
      });
    } catch (e) {
      print('Error fetching consumption stats: $e');
      setState(() {
        _isLoadingStats = false;
      });
    }
  }

  Future<void> _fetchConsumptionTrends() async {
    try {
      final data = await _apiService.getConsumptionTrends();
      setState(() {
        _consumptionTrends = data['data'];
        _isLoadingTrends = false;
      });
    } catch (e) {
      print('Error fetching consumption trends: $e');
      setState(() {
        _isLoadingTrends = false;
      });
    }
  }

  Future<void> _onRefresh() async {
    setState(() {
      _isRefreshing = true;
    });
    await _loadAllData();
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'warning_amber_rounded':
        return Icons.warning_amber_rounded;
      case 'build_circle_rounded':
        return Icons.build_circle_rounded;
      default:
        return Icons.campaign_outlined;
    }
  }

  Color _getColor(String hexColor) {
    hexColor = hexColor.replaceAll('#', '');
    return Color(int.parse('FF$hexColor', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      appBar: _buildAppBar(),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildDashboardTab(),
          _buildServicesTab(),
          ProfileScreen(
            accountName: widget.accountName,
            accountNumber: widget.accountNumber,
            mobileNumber: widget.mobileNumber,
            meterNumber: widget.meterNumber,
            custcode: widget.custcode,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationWidget(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(110),
      child: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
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
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.4)),
                    ),
                    child: const Icon(
                      Icons.water_drop_outlined,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "CONSUMO",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                          ),
                        ),
                        Text(
                          _currentIndex == 0
                              ? "Water Consumers • LGU Cagwait"
                              : _currentIndex == 1
                              ? "Water Services"
                              : "Account Information",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: _showLogoutDialog,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.logout,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardTab() {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: Colors.blue,
      backgroundColor: Colors.white,
      displacement: 40,
      child: SafeArea(
        child:
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).padding.bottom,
                  ),
                  child: Column(
                    children: [
                      _buildAccountInfoCard(),
                      _buildConsumptionCard(),
                      _buildPublicAdvisorySection(),
                    ],
                  ),
                ),
      ),
    );
  }

  // Update the _buildServicesTab method
  Widget _buildServicesTab() {
    return Container(
      color: const Color(0xFFF4F4F4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 20, top: 16, bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Services',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Quick access to water services',
                  style: TextStyle(fontSize: 15, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildMinimalListItem(
                  icon: Icons.report,
                  iconColor: const Color(0xFFEF4444),
                  title: 'Report Issue',
                  subtitle: 'Report water leakage or other issues',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ReportLeakage()),
                    );
                  },
                ),
                _buildMinimalListItem(
                  icon: Icons.list_alt,
                  iconColor: const Color(0xFF10B981),
                  title: 'My Reports',
                  subtitle: 'View all your submitted reports',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ViewReports()),
                    );
                  },
                ),
                _buildMinimalListItem(
                  icon: Icons.support_agent,
                  iconColor: const Color(0xFF3B82F6),
                  title: 'Customer Support',
                  subtitle: 'Get help from our support team',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CustomerSupportScreen(),
                      ),
                    );
                  },
                ),
                _buildMinimalListItem(
                  icon: Icons.chat_bubble_outline,
                  iconColor: const Color(0xFF8B5CF6),
                  title: 'Support Tickets',
                  subtitle: 'View your support tickets',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ViewCustomerSupport(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMinimalListItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade100, width: 1),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 24, color: iconColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountInfoCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _currentIndex = 2;
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E4EB7), Color(0xFF0F5ECD)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.accountName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.accountNumber,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 13,
                        ),
                      ),
                      if (widget.meterNumber != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Meter: ${widget.meterNumber}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white70,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConsumptionCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.blueGrey.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 30,
              offset: const Offset(0, 20),
              spreadRadius: -12,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: const [
                Icon(Icons.water_drop_outlined, color: Colors.blueAccent),
                SizedBox(width: 8),
                Text(
                  'Water Consumption',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.blueAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_isLoadingConsumptions)
              const Center(child: CircularProgressIndicator())
            else if (_waterConsumptions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    'No consumption data available',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              _buildConsumptionData(),
          ],
        ),
      ),
    );
  }

  Widget _buildConsumptionData() {
    final latest = _waterConsumptions.first;
    final previous =
        _waterConsumptions.length > 1 ? _waterConsumptions[1] : null;
    final recent = _waterConsumptions.skip(1).take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Latest Reading • ${latest.billingPeriod}',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${latest.consumption.toStringAsFixed(1)} m³',
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            _buildUsageBadge(latest, previous),
          ],
        ),
        const SizedBox(height: 16),
        Divider(color: Colors.grey.shade200),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Months',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
            if (_isLoadingTrends)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (_consumptionTrends.isNotEmpty)
              Text(
                'Avg: ${_consumptionTrends['summary']['average_monthly']} m³',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blue.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (recent.isNotEmpty)
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recent.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                return _buildRecentConsumptionTile(recent[index]);
              },
            ),
          )
        else
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: Text(
                'No recent consumption data',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildUsageBadge(WaterConsumption latest, WaterConsumption? previous) {
    if (previous == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'First Reading',
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w600),
        ),
      );
    }
    final difference = latest.consumption - previous.consumption;
    final isIncrease = difference >= 0;
    final color =
        isIncrease ? const Color.fromARGB(255, 52, 45, 255) : Colors.green;
    final icon = isIncrease ? Icons.trending_up : Icons.trending_down;
    final text =
        isIncrease
            ? 'vs last month +${difference.toStringAsFixed(1)} m³'
            : 'vs last month ${difference.toStringAsFixed(1)} m³';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentConsumptionTile(WaterConsumption item) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        color: Colors.grey.shade50,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            item.billingPeriod,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 10),
          Text(
            '${item.consumption.toStringAsFixed(1)} m³',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildPublicAdvisorySection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.campaign_outlined, size: 18),
                  SizedBox(width: 6),
                  Text(
                    "Public Advisory",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
              if (!_isLoading && _advisories.isNotEmpty && !_isRefreshing)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_advisories.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child:
                _error != null
                    ? Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    )
                    : _advisories.isEmpty
                    ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'No advisories at this time',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                    : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      itemCount: _advisories.length,
                      separatorBuilder:
                          (_, __) =>
                              Divider(height: 1, color: Colors.grey.shade200),
                      itemBuilder: (context, index) {
                        final advisory = _advisories[index];
                        final accentColor = _getColor(advisory['accent']);

                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _showAdvisoryDialog(context, advisory),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: accentColor.withOpacity(0.15),
                                  ),
                                  padding: const EdgeInsets.all(10),
                                  child: Icon(
                                    _getIconData(advisory['icon']),
                                    color: accentColor,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        advisory['title'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        advisory['message'],
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: Colors.grey.shade700,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        advisory['time_label'],
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: accentColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.logout, color: Color(0xFFEF4444)),
              SizedBox(width: 12),
              Text(
                'Logout',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF64748B),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _logout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Logout',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _logout() async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await _apiService.logout();

      if (mounted) {
        Navigator.pop(context);
        Navigator.pushReplacementNamed(context, '/');
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAdvisoryDialog(BuildContext context, dynamic advisory) {
    final accentColor = _getColor(advisory['accent']);

    showDialog(
      context: context,
      builder:
          (_) => Dialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accentColor.withOpacity(0.12),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Icon(
                          _getIconData(advisory['icon']),
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          advisory['title'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    advisory['message'],
                    style: const TextStyle(fontSize: 14.5, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    advisory['time_label'],
                    style: TextStyle(
                      fontSize: 12,
                      color: accentColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return '${date.day} ${_getMonthAbbreviation(date.month)} ${date.year}';
  }

  String _getMonthAbbreviation(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}

// Add this to your dashboard_screen.dart

class WaterConsumption {
  final int id;
  final String custcode;
  final int currentReading;
  final int previousReading;
  final double consumption;
  final DateTime? startDate;
  final DateTime? endDate;
  final String billingPeriod;
  final int reportsCount;
  final List<Map<String, dynamic>> reports;

  WaterConsumption({
    required this.id,
    required this.custcode,
    required this.currentReading,
    required this.previousReading,
    required this.consumption,
    this.startDate,
    this.endDate,
    required this.billingPeriod,
    this.reportsCount = 0,
    this.reports = const [],
  });

  factory WaterConsumption.fromJson(Map<String, dynamic> json) {
    return WaterConsumption(
      id: json['id'] ?? 0,
      custcode: json['custcode']?.toString() ?? '',
      currentReading: json['current_reading'] ?? 0,
      previousReading: json['previous_reading'] ?? 0,
      consumption: (json['consumption'] ?? 0).toDouble(),
      startDate:
          json['start_date'] != null
              ? DateTime.parse(json['start_date'])
              : null,
      endDate:
          json['end_date'] != null ? DateTime.parse(json['end_date']) : null,
      billingPeriod: json['billing_period'] ?? 'N/A',
      reportsCount: json['reports_count'] ?? 0,
      reports:
          json['reports'] != null
              ? List<Map<String, dynamic>>.from(json['reports'])
              : [],
    );
  }
}
