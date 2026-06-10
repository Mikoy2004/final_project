import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../database/databasehelper.dart';
import '../models/equipment.dart';

class AvailabilityTracking extends StatefulWidget {
  final bool canUpdateStatus;
  const AvailabilityTracking({super.key, this.canUpdateStatus = false});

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
    if (!mounted) return;
    setState(() {
      _equipmentList = equipment;
      _isLoading = false;
    });
  }

  Future<void> _changeEquipmentStatus(
      Equipment equipment, String status) async {
    if (equipment.availabilityStatus == status) return;

    await _db.updateEquipmentStatus(equipment.id!, status);
    await _loadEquipment();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Equipment status updated'),
        backgroundColor: Colors.green,
      ),
    );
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
              const PopupMenuItem(
                value: 'Under Maintenance',
                child: Text('Under Maintenance'),
              ),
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
                                leading: _buildEquipmentImage(equipment),
                                title: Text(equipment.equipmentName),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Owner: ${equipment.ownerName}'),
                                    Text('Location: ${equipment.location}'),
                                  ],
                                ),
                                trailing: widget.canUpdateStatus
                                    ? PopupMenuButton<String>(
                                        tooltip: 'Change status',
                                        onSelected: (status) =>
                                            _changeEquipmentStatus(
                                          equipment,
                                          status,
                                        ),
                                        itemBuilder: (context) => const [
                                          PopupMenuItem(
                                            value: 'Available',
                                            child: Text('Available'),
                                          ),
                                          PopupMenuItem(
                                            value: 'Reserved',
                                            child: Text('Reserved'),
                                          ),
                                          PopupMenuItem(
                                            value: 'Borrowed',
                                            child: Text('Borrowed'),
                                          ),
                                          PopupMenuItem(
                                            value: 'Under Maintenance',
                                            child: Text('Under Maintenance'),
                                          ),
                                        ],
                                        child: _buildStatusBadge(
                                          equipment.availabilityStatus,
                                        ),
                                      )
                                    : _buildStatusBadge(
                                        equipment.availabilityStatus,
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

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: _getStatusColor(status),
          fontWeight: FontWeight.bold,
          fontSize: 12,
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
    final count =
        _equipmentList.where((e) => e.availabilityStatus == status).length;
    return Expanded(
      child: Card(
        color: color.withValues(alpha: 0.1),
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

  Widget _buildEquipmentImage(Equipment equipment) {
    final imageBytes = _decodeImageDataUrl(equipment.imagePath);

    if (imageBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.memory(
          imageBytes,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
        ),
      );
    }

    final imagePath = equipment.imagePath;
    if (imagePath != null && imagePath.startsWith('http')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imagePath,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              _buildEquipmentFallback(equipment),
        ),
      );
    }

    return _buildEquipmentFallback(equipment);
  }

  Widget _buildEquipmentFallback(Equipment equipment) {
    return Icon(
      _getStatusIcon(equipment.availabilityStatus),
      color: _getStatusColor(equipment.availabilityStatus),
      size: 32,
    );
  }

  Uint8List? _decodeImageDataUrl(String? dataUrl) {
    if (dataUrl == null || !dataUrl.startsWith('data:image')) return null;

    final commaIndex = dataUrl.indexOf(',');
    if (commaIndex == -1) return null;

    return base64Decode(dataUrl.substring(commaIndex + 1));
  }
}
