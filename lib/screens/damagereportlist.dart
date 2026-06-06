import 'package:flutter/material.dart';
import '../database/databasehelper.dart';
import '../models/damagereport.dart';

class DamageReportList extends StatefulWidget {
  const DamageReportList({super.key});

  @override
  State<DamageReportList> createState() => _DamageReportListState();
}

class _DamageReportListState extends State<DamageReportList> {
  final _db = DatabaseHelper.instance;
  List<DamageReport> _reports = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _isLoading = true);
    final reports = await _db.getAllDamageReports();
    setState(() {
      _reports = reports;
      _isLoading = false;
    });
  }

  Future<void> _updateRepairStatus(DamageReport report, String newStatus) async {
    await _db.updateRepairStatus(report.id!, newStatus);

    // Update equipment status
    String equipmentStatus;
    if (newStatus == 'Repaired') {
      equipmentStatus = 'Available';
    } else if (newStatus == 'Under Repair') {
      equipmentStatus = 'Under Maintenance';
    } else {
      equipmentStatus = 'Under Maintenance';
    }
    await _db.updateEquipmentStatus(report.equipmentId, equipmentStatus);

    _loadReports();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.red;
      case 'Under Repair':
        return Colors.orange;
      case 'Repaired':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Damage Reports')),
      body: RefreshIndicator(
        onRefresh: _loadReports,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _reports.isEmpty
                ? const Center(child: Text('No damage reports'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _reports.length,
                    itemBuilder: (context, index) {
                      final report = _reports[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    report.equipmentName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(report.repairStatus).withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      report.repairStatus,
                                      style: TextStyle(
                                        color: _getStatusColor(report.repairStatus),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('Reported by: ${report.reportedBy}'),
                              Text('Date: ${report.dateReported.toString().split(' ')[0]}'),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  report.damageDescription,
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),

                              // Admin actions for repair status
                              if (report.repairStatus == 'Pending' || report.repairStatus == 'Under Repair')
                                Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      if (report.repairStatus == 'Pending')
                                        ElevatedButton(
                                          onPressed: () => _updateRepairStatus(report, 'Under Repair'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.orange,
                                          ),
                                          child: const Text('Start Repair'),
                                        ),
                                      if (report.repairStatus == 'Under Repair')
                                        ElevatedButton(
                                          onPressed: () => _updateRepairStatus(report, 'Repaired'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green,
                                          ),
                                          child: const Text('Mark as Repaired'),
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
    );
  }
}