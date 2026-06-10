import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../database/databasehelper.dart';
import '../models/damagereport.dart';
import '../models/equipment.dart';

class DamageReportForm extends StatefulWidget {
  final String? farmerName;
  const DamageReportForm({super.key, this.farmerName});

  @override
  State<DamageReportForm> createState() => _DamageReportFormState();
}

class _DamageReportFormState extends State<DamageReportForm> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _db = DatabaseHelper.instance;

  List<Equipment> _equipmentList = [];
  Equipment? _selectedEquipment;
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

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedEquipment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select equipment'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final report = DamageReport(
      equipmentName: _selectedEquipment!.equipmentName,
      equipmentId: _selectedEquipment!.id!,
      reportedBy: widget.farmerName ?? 'Anonymous',
      damageDescription: _descriptionController.text.trim(),
      dateReported: DateTime.now(),
      repairStatus: 'Pending',
    );

    await _db.insertDamageReport(report);

    // Update equipment status
    await _db.updateEquipmentStatus(
        _selectedEquipment!.id!, 'Under Maintenance');

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Damage report submitted successfully!'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final optionTextWidth =
        (MediaQuery.of(context).size.width - 130).clamp(120.0, 260.0);

    return Scaffold(
      appBar: AppBar(title: const Text('Report Damage')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Equipment selection
                    DropdownButtonFormField<Equipment>(
                      initialValue: _selectedEquipment,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Select Damaged Equipment',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      items: _equipmentList.map((equipment) {
                        return DropdownMenuItem(
                          value: equipment,
                          child:
                              _buildEquipmentOption(equipment, optionTextWidth),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedEquipment = value);
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Please select equipment';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Damage description
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        labelText: 'Describe the damage',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please describe the damage';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    ElevatedButton(
                      onPressed: _submitReport,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Submit Damage Report',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildEquipmentOption(Equipment equipment, double textWidth) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildEquipmentThumbnail(equipment),
        const SizedBox(width: 10),
        SizedBox(
          width: textWidth,
          child: Text(
            equipment.equipmentName,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildEquipmentThumbnail(Equipment equipment) {
    final imageBytes = _decodeImageDataUrl(equipment.imagePath);

    if (imageBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.memory(
          imageBytes,
          width: 36,
          height: 36,
          fit: BoxFit.cover,
        ),
      );
    }

    final imagePath = equipment.imagePath;
    if (imagePath != null && imagePath.startsWith('http')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          imagePath,
          width: 36,
          height: 36,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              _buildEquipmentFallback(),
        ),
      );
    }

    return _buildEquipmentFallback();
  }

  Widget _buildEquipmentFallback() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(
        Icons.precision_manufacturing,
        color: Colors.red.shade700,
        size: 20,
      ),
    );
  }

  Uint8List? _decodeImageDataUrl(String? dataUrl) {
    if (dataUrl == null || !dataUrl.startsWith('data:image')) return null;

    final commaIndex = dataUrl.indexOf(',');
    if (commaIndex == -1) return null;

    try {
      return base64Decode(dataUrl.substring(commaIndex + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }
}
