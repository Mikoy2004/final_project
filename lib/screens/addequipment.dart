import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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
  String? _imageDataUrl;
  bool _isPickingImage = false;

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
      _imageDataUrl = widget.equipment!.imagePath;
    }
  }

  Future<void> _pickImage() async {
    setState(() => _isPickingImage = true);

    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 700,
        imageQuality: 60,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();
      final mimeType = image.mimeType ?? _mimeTypeFromPath(image.name);

      if (!mounted) return;
      setState(() {
        _imageDataUrl = 'data:$mimeType;base64,${base64Encode(bytes)}';
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to select image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  String _mimeTypeFromPath(String path) {
    final lowerPath = path.toLowerCase();
    if (lowerPath.endsWith('.png')) return 'image/png';
    if (lowerPath.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  Uint8List? _decodeImageDataUrl(String? dataUrl) {
    if (dataUrl == null || !dataUrl.startsWith('data:image')) return null;

    final commaIndex = dataUrl.indexOf(',');
    if (commaIndex == -1) return null;

    return base64Decode(dataUrl.substring(commaIndex + 1));
  }

  void _removeImage() {
    setState(() => _imageDataUrl = null);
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
      imagePath: _imageDataUrl,
    );

    if (widget.equipment != null) {
      await db.updateEquipment(equipment);
    } else {
      await db.insertEquipment(equipment);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.equipment != null
            ? 'Equipment updated!'
            : 'Equipment added!'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(widget.equipment != null ? 'Edit Equipment' : 'Add Equipment'),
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
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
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

              _buildImagePicker(),
              const SizedBox(height: 16),

              // Category dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                      value: category, child: Text(category));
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
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: 'Location',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _ownerController,
                decoration: InputDecoration(
                  labelText: 'Owner/Cooperative Name',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Condition status
              DropdownButtonFormField<String>(
                initialValue: _selectedCondition,
                decoration: InputDecoration(
                  labelText: 'Condition',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: const [
                  DropdownMenuItem(value: 'Good', child: Text('Good')),
                  DropdownMenuItem(value: 'Fair', child: Text('Fair')),
                  DropdownMenuItem(
                      value: 'Needs Repair', child: Text('Needs Repair')),
                ],
                onChanged: (value) {
                  setState(() => _selectedCondition = value!);
                },
              ),
              const SizedBox(height: 16),

              // Availability status
              DropdownButtonFormField<String>(
                initialValue: _selectedAvailability,
                decoration: InputDecoration(
                  labelText: 'Availability',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'Available', child: Text('Available')),
                  DropdownMenuItem(value: 'Reserved', child: Text('Reserved')),
                  DropdownMenuItem(value: 'Borrowed', child: Text('Borrowed')),
                  DropdownMenuItem(
                      value: 'Under Maintenance',
                      child: Text('Under Maintenance')),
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
                  widget.equipment != null
                      ? 'Update Equipment'
                      : 'Add Equipment',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    final imageBytes = _decodeImageDataUrl(_imageDataUrl);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.shade100),
          ),
          clipBehavior: Clip.antiAlias,
          child: imageBytes == null
              ? Center(
                  child: Icon(
                    Icons.add_photo_alternate,
                    color: Colors.green.shade700,
                    size: 48,
                  ),
                )
              : Image.memory(
                  imageBytes,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isPickingImage ? null : _pickImage,
                icon: const Icon(Icons.photo_library),
                label: Text(imageBytes == null ? 'Add Image' : 'Change Image'),
              ),
            ),
            if (imageBytes != null) ...[
              const SizedBox(width: 8),
              IconButton.outlined(
                onPressed: _removeImage,
                icon: const Icon(Icons.delete),
                tooltip: 'Remove image',
              ),
            ],
          ],
        ),
      ],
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
