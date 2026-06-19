import 'package:flutter/material.dart';
import '../database/databasehelper.dart';
import '../models/equipment.dart';
import 'availabilitytracking.dart';
import 'damagereportlist.dart';
import 'equipmentlist.dart';
import 'loginscreen.dart';

class StaffDashboard extends StatefulWidget {
  final String userName;

  const StaffDashboard({
    super.key,
    required this.userName,
  });

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard> {
  final _db = DatabaseHelper.instance;
  int _totalEquipment = 0;
  int _availableEquipment = 0;
  int _borrowedEquipment = 0;
  int _maintenanceEquipment = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final equipment = await _db.getAllEquipment();

    if (!mounted) return;
    setState(() {
      _totalEquipment = equipment.length;
      _availableEquipment = _countByStatus(equipment, 'Available');
      _borrowedEquipment = _countByStatus(equipment, 'Borrowed');
      _maintenanceEquipment = _countByStatus(equipment, 'Under Maintenance');
      _isLoading = false;
    });
  }

  int _countByStatus(List<Equipment> equipment, String status) {
    return equipment.where((item) => item.availabilityStatus == status).length;
  }

  Future<void> _openModule(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
    _loadStats();
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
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
                          Icons.badge,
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
                              'Welcome, LGU Staff',
                              style: TextStyle(color: Colors.grey.shade700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.userName,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade800,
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
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.35,
                  children: [
                    _buildStatCard(
                      'Total Equipment',
                      _totalEquipment.toString(),
                      Icons.inventory,
                      Colors.blue,
                    ),
                    _buildStatCard(
                      'Available',
                      _availableEquipment.toString(),
                      Icons.check_circle,
                      Colors.green,
                    ),
                    _buildStatCard(
                      'Borrowed',
                      _borrowedEquipment.toString(),
                      Icons.sync,
                      Colors.orange,
                    ),
                    _buildStatCard(
                      'Maintenance',
                      _maintenanceEquipment.toString(),
                      Icons.build,
                      Colors.red,
                    ),
                  ],
                ),
              const SizedBox(height: 24),
              Text(
                'Staff Modules',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade700,
                ),
              ),
              const SizedBox(height: 12),
              _buildModuleButton(
                'Equipment Inventory',
                'Add, edit, delete, and update equipment status',
                Icons.precision_manufacturing,
                Colors.green,
                () => _openModule(const EquipmentList()),
              ),
              _buildModuleButton(
                'Availability Tracking',
                'Monitor and change current equipment availability',
                Icons.track_changes,
                Colors.blue,
                () => _openModule(
                    const AvailabilityTracking(canUpdateStatus: true)),
              ),
              _buildModuleButton(
                'Damage Reports',
                'Review reports and update repair progress',
                Icons.report_problem,
                Colors.red,
                () => _openModule(const DamageReportList()),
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

  Widget _buildModuleButton(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
