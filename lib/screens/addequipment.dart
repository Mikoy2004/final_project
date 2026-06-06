import 'package:flutter/material.dart';
import '../database/databasehelper.dart';
import '../models/equipment.dart';

class AddEquipment extends StatefulWidget {
  final Equipment? equipment;
  const AddEquipment({super.key, this.equipment});

  @override
  State<AddEquipment> createState() => _AddEquipmentState();
}

class _AddEquipmentState extends State<AddEquipment> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _ownerController = TextEditingController();

  String _selectedCategory = 'Land Preparation';
  String _selectedCondition = 'Good';
  String _selectedAvailability = 'Available';

  final List<String> _categories = [
    'Land Preparation',
    'Planting',
    'Harvesting',
    'Irrigation',
    'Post-Harvest',
    'Others',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.equipment != null) {
      _nameController.text = widget.equipment!.equipmentName;
      _descriptionController.text = widget.equipment!.description;
      _locationController.text = widget.equipment!.location;
      _ownerController.text = widget.equipment!.ownerName;
      _selectedCategory = widget.equipment!.category;
      _selectedCondition = widget.equipment!.conditionStatus;
      _selectedAvailability = widget.equipment!.availabilityStatus;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final db = DatabaseHelper.instance;
    final equipment = Equipment(
      id: widget.equipment?.id,
      equipmentName: _nameController.text.trim(),
      category: _selectedCategory,
      description: _descriptionController.text.trim(),
      availabilityStatus: _selectedAvailability,
      conditionStatus: _selectedCondition,
      location: _locationController.text.trim(),
      ownerName: _ownerController.text.trim(),
    );

    if (widget.equipment != null) {
      await db.updateEquipment(equipment);
    } else {
      await db.insertEquipment(equipment);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.equipment != null ? 'Equipment updated!' : 'Equipment added!'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.equipment != null ? 'Edit Equipment' : 'Add Equipment'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Equipment Name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter equipment name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Category dropdown
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(value: category, child: Text(category));
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedCategory = value!);
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: 'Location',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _ownerController,
                decoration: InputDecoration(
                  labelText: 'Owner/Cooperative Name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Condition status
              DropdownButtonFormField<String>(
                value: _selectedCondition,
                decoration: InputDecoration(
                  labelText: 'Condition',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: const [
                  DropdownMenuItem(value: 'Good', child: Text('Good')),
                  DropdownMenuItem(value: 'Fair', child: Text('Fair')),
                  DropdownMenuItem(value: 'Needs Repair', child: Text('Needs Repair')),
                ],
                onChanged: (value) {
                  setState(() => _selectedCondition = value!);
                },
              ),
              const SizedBox(height: 16),

              // Availability status
              DropdownButtonFormField<String>(
                value: _selectedAvailability,
                decoration: InputDecoration(
                  labelText: 'Availability',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: const [
                  DropdownMenuItem(value: 'Available', child: Text('Available')),
                  DropdownMenuItem(value: 'Reserved', child: Text('Reserved')),
                  DropdownMenuItem(value: 'Borrowed', child: Text('Borrowed')),
                  DropdownMenuItem(value: 'Under Maintenance', child: Text('Under Maintenance')),
                ],
                onChanged: (value) {
                  setState(() => _selectedAvailability = value!);
                },
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  widget.equipment != null ? 'Update Equipment' : 'Add Equipment',
                  style: const TextStyle(fontSize: 18),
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
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _ownerController.dispose();
    super.dispose();
  }
}