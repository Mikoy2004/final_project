import 'package:flutter/material.dart';
import '../database/databasehelper.dart';
import 'equipmentlist.dart';
import 'reservationlist.dart';
import 'borrowinghistoryscreen.dart';
import 'damagereportlist.dart';
import 'availabilitytracking.dart';
import 'loginscreen.dart';
import 'accountapprovalscreen.dart';
import 'accountmanagementscreen.dart';

class AdminDashboard extends StatefulWidget {
  final String userName;
  final String? currentUserUid;

  const AdminDashboard({
    super.key,
    this.userName = 'Admin',
    this.currentUserUid,
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final _db = DatabaseHelper.instance;
  int _equipmentCount = 0;
  int _totalReservations = 0;
  int _pendingReservations = 0;
  int _availableEquipment = 0;
  int _damagedEquipment = 0;
  int _pendingApprovals = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final equipmentCount = await _db.getEquipmentCount();
    final totalReservations = await _db.getTotalReservations();
    final pendingReservations = await _db.getPendingReservationsCount();
    final availableEquipment = await _db.getAvailableEquipmentCount();
    final damagedEquipment = await _db.getDamagedEquipmentCount();
    final pendingApprovals = await _db.getPendingRoleApprovalsCount();

    if (!mounted) return;
    setState(() {
      _equipmentCount = equipmentCount;
      _totalReservations = totalReservations;
      _pendingReservations = pendingReservations;
      _availableEquipment = availableEquipment;
      _damagedEquipment = damagedEquipment;
      _pendingApprovals = pendingApprovals;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                color: Colors.green.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.green.shade200,
                        child: Icon(
                          Icons.admin_panel_settings,
                          size: 34,
                          color: Colors.green.shade800,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome,',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            Text(
                              widget.userName,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade800,
                              ),
                            ),
                            Text(
                              'System Overview',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Stats Grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.5,
                children: [
                  _buildStatCard(
                    'Total Equipment',
                    _equipmentCount.toString(),
                    Icons.precision_manufacturing,
                    Colors.blue,
                  ),
                  _buildStatCard(
                    'Total Reservations',
                    _totalReservations.toString(),
                    Icons.calendar_today,
                    Colors.green,
                  ),
                  _buildStatCard(
                    'Pending Requests',
                    _pendingReservations.toString(),
                    Icons.pending_actions,
                    Colors.orange,
                  ),
                  _buildStatCard(
                    'Available',
                    _availableEquipment.toString(),
                    Icons.check_circle,
                    Colors.teal,
                  ),
                  _buildStatCard(
                    'Damaged Equipment',
                    _damagedEquipment.toString(),
                    Icons.warning,
                    Colors.red,
                  ),
                  _buildStatCard(
                    'Account Approvals',
                    _pendingApprovals.toString(),
                    Icons.verified_user,
                    Colors.purple,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Menu buttons
              Text(
                'Management',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade700,
                ),
              ),
              const SizedBox(height: 12),

              _buildMenuButton(
                'Account Approvals',
                Icons.verified_user,
                () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AccountApprovalScreen(),
                    ),
                  );
                  _loadStats();
                },
              ),
              _buildMenuButton(
                'Approved Accounts',
                Icons.people_alt,
                () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AccountManagementScreen(
                        currentUserUid: widget.currentUserUid,
                      ),
                    ),
                  );
                  _loadStats();
                },
              ),
              _buildMenuButton(
                'Equipment Inventory',
                Icons.inventory,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const EquipmentList()),
                ),
              ),
              _buildMenuButton(
                'Reservations',
                Icons.book_online,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ReservationList()),
                ),
              ),
              _buildMenuButton(
                'Borrowing History',
                Icons.history,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const BorrowingHistoryScreen()),
                ),
              ),
              _buildMenuButton(
                'Damage Reports',
                Icons.report_problem,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const DamageReportList()),
                ),
              ),
              _buildMenuButton(
                'Availability Tracking',
                Icons.track_changes,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AvailabilityTracking()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(String title, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Colors.green.shade700),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}
