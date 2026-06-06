class Equipment {
  final int? id;
  final String equipmentName;
  final String category;
  final String description;
  String availabilityStatus; // Available, Reserved, Borrowed, Under Maintenance
  final String conditionStatus; // Good, Fair, Needs Repair
  final String location;
  final String? imagePath;
  final String ownerName;

  Equipment({
    this.id,
    required this.equipmentName,
    required this.category,
    required this.description,
    this.availabilityStatus = 'Available',
    required this.conditionStatus,
    required this.location,
    this.imagePath,
    required this.ownerName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'equipment_name': equipmentName,
      'category': category,
      'description': description,
      'availability_status': availabilityStatus,
      'condition_status': conditionStatus,
      'location': location,
      'image_path': imagePath,
      'owner_name': ownerName,
    };
  }

  factory Equipment.fromMap(Map<String, dynamic> map) {
    return Equipment(
      id: map['id'],
      equipmentName: map['equipment_name'],
      category: map['category'],
      description: map['description'],
      availabilityStatus: map['availability_status'],
      conditionStatus: map['condition_status'],
      location: map['location'],
      imagePath: map['image_path'],
      ownerName: map['owner_name'],
    );
  }
}