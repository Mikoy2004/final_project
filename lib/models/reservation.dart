class Reservation {
  final int? id;
  final String farmerName;
  final int equipmentId;
  final String equipmentName;
  final DateTime reservationDate;
  final DateTime returnDate;
  final String purpose;
  String status; // Pending, Approved, Rejected, Completed

  Reservation({
    this.id,
    required this.farmerName,
    required this.equipmentId,
    required this.equipmentName,
    required this.reservationDate,
    required this.returnDate,
    required this.purpose,
    this.status = 'Pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'farmer_name': farmerName,
      'equipment_id': equipmentId,
      'equipment_name': equipmentName,
      'reservation_date': reservationDate.toIso8601String(),
      'return_date': returnDate.toIso8601String(),
      'purpose': purpose,
      'status': status,
    };
  }

  factory Reservation.fromMap(Map<String, dynamic> map) {
    return Reservation(
      id: map['id'],
      farmerName: map['farmer_name'],
      equipmentId: map['equipment_id'],
      equipmentName: map['equipment_name'],
      reservationDate: DateTime.parse(map['reservation_date']),
      returnDate: DateTime.parse(map['return_date']),
      purpose: map['purpose'],
      status: map['status'],
    );
  }
}