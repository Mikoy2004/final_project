class DamageReport {
  final int? id;
  final String equipmentName;
  final int equipmentId;
  final String reportedBy;
  final String damageDescription;
  final DateTime dateReported;
  String repairStatus; // Pending, Under Repair, Repaired

  DamageReport({
    this.id,
    required this.equipmentName,
    required this.equipmentId,
    required this.reportedBy,
    required this.damageDescription,
    required this.dateReported,
    this.repairStatus = 'Pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'equipment_name': equipmentName,
      'equipment_id': equipmentId,
      'reported_by': reportedBy,
      'damage_description': damageDescription,
      'date_reported': dateReported.toIso8601String(),
      'repair_status': repairStatus,
    };
  }

  factory DamageReport.fromMap(Map<String, dynamic> map) {
    return DamageReport(
      id: map['id'],
      equipmentName: map['equipment_name'],
      equipmentId: map['equipment_id'],
      reportedBy: map['reported_by'],
      damageDescription: map['damage_description'],
      dateReported: DateTime.parse(map['date_reported']),
      repairStatus: map['repair_status'],
    );
  }
}