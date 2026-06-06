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

  @override
  void initState() {
    super.initState();
    _loadAvailableEquipment();
  }

  Future<void> _loadAvailableEquipment() async {
    setState(() => _isLoading = true);
    final equipment = await _db.getAvailableEquipment();
    setState(() {
      _availableEquipment = equipment;
      _isLoading = false;
    });
  }

  Future<void> _selectDate(BuildContext context, bool isReservation) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isReservation ? _reservationDate : _returnDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: isReservation ? 'Select reservation date' : 'Select return date',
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
    return Scaffold(
      appBar: AppBar(title: const Text('Reserve Equipment')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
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
                    DropdownButtonFormField<Equipment>(
                      value: _selectedEquipment,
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
                          child: Text(equipment.equipmentName),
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
                              DateFormat('MMM dd, yyyy').format(_reservationDate),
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
                              DateFormat('MMM dd, yyyy').format(_returnDate),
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
                      onPressed: _submitReservation,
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

  @override
  void dispose() {
    _purposeController.dispose();
    super.dispose();
  }
}