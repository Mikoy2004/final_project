import 'package:flutter/material.dart';
import '../database/databasehelper.dart';
import '../models/equipment.dart';

class AvailabilityTracking extends StatefulWidget {
  const AvailabilityTracking({super.key});

  @override
  State<AvailabilityTracking> createState() => _AvailabilityTrackingState();
}

class _AvailabilityTrackingState extends State<AvailabilityTracking> {
  final _db = DatabaseHelper.instance;
  List<Equipment> _equipmentList = [];
  bool _isLoading = true;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadEquipment();
  }

  Future<void> _loadEquipment() async {
    setState(() => _isLoading = true);
    final equipment = await _db.getAllEquipment();
    setState(() {
      _equipmentList = equipment;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Availability Tracking'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _selectedFilter = value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'All', child: Text('All')),
              const PopupMenuItem(value: 'Available', child: Text('Available')),
              const PopupMenuItem(value: 'Reserved', child: Text('Reserved')),
              const PopupMenuItem(value: 'Borrowed', child: Text('Borrowed')),
              const PopupMenuItem(value: 'Under Maintenance', child: Text('Under Maintenance')),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadEquipment,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _equipmentList.isEmpty
                ? const Center(child: Text('No equipment found'))
                : Column(
                    children: [
                      // Summary cards
                      Container(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            _buildSummaryCard('Available', Colors.green),
                            const SizedBox(width: 8),
                            _buildSummaryCard('Reserved', Colors.orange),
                            const SizedBox(width: 8),
                            _buildSummaryCard('Borrowed', Colors.blue),
                            const SizedBox(width: 8),
                            _buildSummaryCard('Maint.', Colors.red),
                          ],
                        ),
                      ),

                      // Equipment list
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _getFilteredList().length,
                          itemBuilder: (context, index) {
                            final equipment = _getFilteredList()[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: Icon(
                                  _getStatusIcon(equipment.availabilityStatus),
                                  color: _getStatusColor(equipment.availabilityStatus),
                                  size: 32,
                                ),
                                title: Text(equipment.equipmentName),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Owner: ${equipment.ownerName}'),
                                    Text('Location: ${equipment.location}'),
                                  ],
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(equipment.availabilityStatus).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    equipment.availabilityStatus,
                                    style: TextStyle(
                                      color: _getStatusColor(equipment.availabilityStatus),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  List<Equipment> _getFilteredList() {
    if (_selectedFilter == 'All') {
      return _equipmentList;
    }
    return _equipmentList
        .where((e) => e.availabilityStatus == _selectedFilter)
        .toList();
  }

  Widget _buildSummaryCard(String status, Color color) {
    final count = _equipmentList
        .where((e) => e.availabilityStatus == status)
        .length;
    return Expanded(
      child: Card(
        color: color.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                status,
                style: TextStyle(
                  fontSize: 10,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Available':
        return Icons.check_circle;
      case 'Reserved':
        return Icons.calendar_today;
      case 'Borrowed':
        return Icons.sync;
      case 'Under Maintenance':
        return Icons.build;
      default:
        return Icons.help;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Available':
        return Colors.green;
      case 'Reserved':
        return Colors.orange;
      case 'Borrowed':
        return Colors.blue;
      case 'Under Maintenance':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}