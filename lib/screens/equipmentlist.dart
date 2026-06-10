import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../database/databasehelper.dart';
import '../models/equipment.dart';
import 'addequipment.dart';

class EquipmentList extends StatefulWidget {
  final String? farmerName;
  const EquipmentList({super.key, this.farmerName});

  @override
  State<EquipmentList> createState() => _EquipmentListState();
}

class _EquipmentListState extends State<EquipmentList> {
  final _db = DatabaseHelper.instance;
  List<Equipment> _equipmentList = [];
  bool _isLoading = true;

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

  Future<void> _deleteEquipment(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Equipment'),
        content: const Text('Are you sure you want to delete this equipment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _db.deleteEquipment(id);
      _loadEquipment();
    }
  }

  Future<void> _changeEquipmentStatus(Equipment equipment) async {
    const statuses = [
      'Available',
      'Reserved',
      'Borrowed',
      'Under Maintenance',
    ];
    String selectedStatus = equipment.availabilityStatus;

    final newStatus = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update ${equipment.equipmentName}'),
        content: DropdownButtonFormField<String>(
          initialValue: selectedStatus,
          decoration: const InputDecoration(
            labelText: 'Availability Status',
            border: OutlineInputBorder(),
          ),
          items: statuses
              .map(
                (status) => DropdownMenuItem(
                  value: status,
                  child: Text(status),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              selectedStatus = value;
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, selectedStatus),
            child: const Text('Update'),
          ),
        ],
      ),
    );

    if (newStatus != null && newStatus != equipment.availabilityStatus) {
      await _db.updateEquipmentStatus(equipment.id!, newStatus);
      await _loadEquipment();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Equipment status updated'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.farmerName != null
              ? 'Available Equipment'
              : 'Equipment Inventory',
        ),
        actions: widget.farmerName == null
            ? [
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddEquipment(),
                      ),
                    );
                    _loadEquipment();
                  },
                ),
              ]
            : null,
      ),
      body: RefreshIndicator(
        onRefresh: _loadEquipment,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _equipmentList.isEmpty
                ? const Center(child: Text('No equipment found'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _equipmentList.length,
                    itemBuilder: (context, index) {
                      final equipment = _equipmentList[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: _buildEquipmentImage(equipment),
                          title: Text(
                            equipment.equipmentName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text('Category: ${equipment.category}'),
                              Text('Owner: ${equipment.ownerName}'),
                              Text('Location: ${equipment.location}'),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(
                                        equipment.availabilityStatus,
                                      ).withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      equipment.availabilityStatus,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: _getStatusColor(
                                          equipment.availabilityStatus,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      equipment.conditionStatus,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: widget.farmerName == null
                              ? PopupMenuButton(
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'status',
                                      child: Text('Change Status'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete'),
                                    ),
                                  ],
                                  onSelected: (value) async {
                                    if (value == 'edit') {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => AddEquipment(
                                              equipment: equipment),
                                        ),
                                      );
                                      _loadEquipment();
                                    } else if (value == 'status') {
                                      _changeEquipmentStatus(equipment);
                                    } else if (value == 'delete') {
                                      _deleteEquipment(equipment.id!);
                                    }
                                  },
                                )
                              : null,
                        ),
                      );
                    },
                  ),
      ),
    );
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
          width: 56,
          height: 56,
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
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              _buildEquipmentFallback(equipment),
        ),
      );
    }

    return _buildEquipmentFallback(equipment);
  }

  Widget _buildEquipmentFallback(Equipment equipment) {
    return CircleAvatar(
      backgroundColor: _getStatusColor(
        equipment.availabilityStatus,
      ).withValues(alpha: 0.2),
      child: Icon(
        Icons.precision_manufacturing,
        color: _getStatusColor(equipment.availabilityStatus),
      ),
    );
  }

  Uint8List? _decodeImageDataUrl(String? dataUrl) {
    if (dataUrl == null || !dataUrl.startsWith('data:image')) return null;

    final commaIndex = dataUrl.indexOf(',');
    if (commaIndex == -1) return null;

    return base64Decode(dataUrl.substring(commaIndex + 1));
  }
}
