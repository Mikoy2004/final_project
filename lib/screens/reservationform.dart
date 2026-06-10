import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/databasehelper.dart';
import '../models/reservation.dart';
import '../models/equipment.dart';

class ReservationForm extends StatefulWidget {
  final String farmerName;
  const ReservationForm({super.key, required this.farmerName});

  @override
  State<ReservationForm> createState() => _ReservationFormState();
}

class _ReservationFormState extends State<ReservationForm> {
  final _formKey = GlobalKey<FormState>();
  final _purposeController = TextEditingController();
  final _db = DatabaseHelper.instance;

  List<Equipment> _availableEquipment = [];
  Equipment? _selectedEquipment;
  DateTime _reservationDate = DateTime.now();
  DateTime _returnDate = DateTime.now().add(const Duration(days: 1));
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadAvailableEquipment();
  }

  Future<void> _loadAvailableEquipment() async {
    setState(() => _isLoading = true);
    try {
      final equipment = await _db.getAvailableEquipment();
      if (!mounted) return;
      setState(() {
        _availableEquipment = equipment;
        _loadError = null;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Unable to load available equipment. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context, bool isReservation) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isReservation ? _reservationDate : _returnDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText:
          isReservation ? 'Select reservation date' : 'Select return date',
    );

    if (picked != null) {
      setState(() {
        if (isReservation) {
          _reservationDate = picked;
          if (_returnDate.isBefore(_reservationDate)) {
            _returnDate = _reservationDate.add(const Duration(days: 1));
          }
        } else {
          _returnDate = picked;
        }
      });
    }
  }

  Future<void> _submitReservation() async {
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

    // Check if equipment is available for the selected dates
    final isAvailable = await _db.isEquipmentAvailable(
      _selectedEquipment!.id!,
      _reservationDate,
      _returnDate,
    );

    if (!mounted) return;
    if (!isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Equipment is already reserved for these dates'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final reservation = Reservation(
      farmerName: widget.farmerName,
      equipmentId: _selectedEquipment!.id!,
      equipmentName: _selectedEquipment!.equipmentName,
      reservationDate: _reservationDate,
      returnDate: _returnDate,
      purpose: _purposeController.text.trim(),
      status: 'Pending',
    );

    await _db.insertReservation(reservation);

    // Update equipment status to Reserved
    await _db.updateEquipmentStatus(_selectedEquipment!.id!, 'Reserved');

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reservation submitted successfully!'),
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
      appBar: AppBar(title: const Text('Reserve Equipment')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? _buildLoadError()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Farmer name (read-only)
                        TextFormField(
                          initialValue: widget.farmerName,
                          decoration: InputDecoration(
                            labelText: 'Farmer Name',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                          ),
                          enabled: false,
                        ),
                        const SizedBox(height: 16),

                        // Equipment selection
                        if (_availableEquipment.isEmpty)
                          _buildNoEquipmentMessage()
                        else
                          DropdownButtonFormField<Equipment>(
                            initialValue: _selectedEquipment,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'Select Equipment',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            items: _availableEquipment.map((equipment) {
                              return DropdownMenuItem(
                                value: equipment,
                                child: _buildEquipmentOption(
                                    equipment, optionTextWidth),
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

                        // Reservation date
                        InkWell(
                          onTap: () => _selectDate(context, true),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Reservation Date',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  DateFormat('MMM dd, yyyy')
                                      .format(_reservationDate),
                                ),
                                const Icon(Icons.calendar_today),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Return date
                        InkWell(
                          onTap: () => _selectDate(context, false),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Return Date',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  DateFormat('MMM dd, yyyy')
                                      .format(_returnDate),
                                ),
                                const Icon(Icons.calendar_today),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Purpose
                        TextFormField(
                          controller: _purposeController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: 'Purpose of borrowing',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please state the purpose';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        ElevatedButton(
                          onPressed: _availableEquipment.isEmpty
                              ? null
                              : _submitReservation,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Submit Reservation',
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

  Widget _buildLoadError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade600, size: 44),
            const SizedBox(height: 12),
            Text(
              _loadError!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.red.shade700),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadAvailableEquipment,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoEquipmentMessage() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade100),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.orange.shade700),
          const SizedBox(width: 10),
          const Expanded(
            child: Text('No equipment is currently available for reservation.'),
          ),
        ],
      ),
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
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(
        Icons.precision_manufacturing,
        color: Colors.green.shade700,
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
    _purposeController.dispose();
    super.dispose();
  }
}
