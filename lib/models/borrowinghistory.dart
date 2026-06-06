class BorrowingHistory {
  final int? id;
  final String farmerName;
  final int equipmentId;
  final String equipmentName;
  final DateTime borrowedDate;
  final DateTime returnedDate;
  final String status;

  BorrowingHistory({
    this.id,
    required this.farmerName,
    required this.equipmentId,
    required this.equipmentName,
    required this.borrowedDate,
    required this.returnedDate,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'farmer_name': farmerName,
      'equipment_id': equipmentId,
      'equipment_name': equipmentName,
      'borrowed_date': borrowedDate.toIso8601String(),
      'returned_date': returnedDate.toIso8601String(),
      'status': status,
    };
  }

  factory BorrowingHistory.fromMap(Map<String, dynamic> map) {
    return BorrowingHistory(
      id: map['id'],
      farmerName: map['farmer_name'],
      equipmentId: map['equipment_id'],
      equipmentName: map['equipment_name'],
      borrowedDate: DateTime.parse(map['borrowed_date']),
      returnedDate: DateTime.parse(map['returned_date']),
      status: map['status'],
    );
  }
}