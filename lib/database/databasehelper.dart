import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/equipment.dart';
import '../models/reservation.dart';
import '../models/borrowinghistory.dart';
import '../models/damagereport.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DatabaseHelper._init();

  Future<void> initialize() async {
    final equipmentSnapshot =
        await _firestore.collection('equipment').limit(1).get();
    if (equipmentSnapshot.docs.isEmpty) {
      await _insertSampleData();
    }
  }

  int _generateId() => DateTime.now().millisecondsSinceEpoch;

  Future<int> insertUser(User user) async {
    final docId = user.uid ?? _firestore.collection('users').doc().id;
    await _firestore
        .collection('users')
        .doc(docId)
        .set(user.toMap(includePassword: false));
    return 1;
  }

  Future<List<User>> getPendingRoleApprovals() async {
    final snapshot = await _firestore
        .collection('users')
        .where('account_status', isEqualTo: 'pending')
        .get();
    final users = snapshot.docs.map((doc) => User.fromMap(doc.data())).toList();
    users.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return users;
  }

  Future<List<User>> getApprovedAccounts() async {
    final snapshot = await _firestore
        .collection('users')
        .where('account_status', isEqualTo: 'approved')
        .get();
    final users = snapshot.docs.map((doc) => User.fromMap(doc.data())).toList();
    users.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return users;
  }

  Future<int> getPendingRoleApprovalsCount() async {
    final snapshot = await _firestore
        .collection('users')
        .where('account_status', isEqualTo: 'pending')
        .get();
    return snapshot.size;
  }

  Future<void> updateUserAccountStatus(User user, String status) async {
    if (user.uid != null) {
      await _firestore.collection('users').doc(user.uid).update({
        'account_status': status,
      });
      return;
    }

    final snapshot = await _firestore
        .collection('users')
        .where('email', isEqualTo: user.email)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return;

    await snapshot.docs.first.reference.update({
      'account_status': status,
    });
  }

  Future<bool> deleteUserAccount(User user) async {
    if (user.uid != null) {
      await _firestore.collection('users').doc(user.uid).delete();
      return true;
    }

    final snapshot = await _firestore
        .collection('users')
        .where('email', isEqualTo: user.email)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return false;

    await snapshot.docs.first.reference.delete();
    return true;
  }

  Future<User?> getUserByEmail(String email) async {
    final snapshot = await _firestore
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return User.fromMap(snapshot.docs.first.data());
  }

  Future<User?> loginUser(String email, String password) async {
    return await getUserByEmail(email);
  }

  Future<int> insertEquipment(Equipment equipment) async {
    final id = equipment.id ?? _generateId();
    final data = equipment.toMap();
    data['id'] = id;
    await _firestore.collection('equipment').doc(id.toString()).set(data);
    return id;
  }

  Future<List<Equipment>> getAllEquipment() async {
    final snapshot = await _firestore.collection('equipment').get();
    return snapshot.docs
        .map(
            (doc) => Equipment.fromMap({...doc.data(), 'id': doc.data()['id']}))
        .toList();
  }

  Future<List<Equipment>> getAvailableEquipment() async {
    final snapshot = await _firestore
        .collection('equipment')
        .where('availability_status', isEqualTo: 'Available')
        .get();
    return snapshot.docs
        .map(
            (doc) => Equipment.fromMap({...doc.data(), 'id': doc.data()['id']}))
        .toList();
  }

  Future<int> updateEquipment(Equipment equipment) async {
    if (equipment.id == null) return 0;
    await _firestore
        .collection('equipment')
        .doc(equipment.id.toString())
        .update(equipment.toMap());
    return 1;
  }

  Future<int> deleteEquipment(int id) async {
    await _firestore.collection('equipment').doc(id.toString()).delete();
    return 1;
  }

  Future<void> updateEquipmentStatus(int id, String status) async {
    await _firestore.collection('equipment').doc(id.toString()).update({
      'availability_status': status,
    });
  }

  Future<int> insertReservation(Reservation reservation) async {
    final id = reservation.id ?? _generateId();
    final data = reservation.toMap();
    data['id'] = id;
    await _firestore.collection('reservations').doc(id.toString()).set(data);
    return id;
  }

  Future<List<Reservation>> getAllReservations() async {
    final snapshot = await _firestore
        .collection('reservations')
        .orderBy('id', descending: true)
        .get();
    return snapshot.docs
        .map((doc) =>
            Reservation.fromMap({...doc.data(), 'id': doc.data()['id']}))
        .toList();
  }

  Future<List<Reservation>> getReservationsByFarmer(String farmerName) async {
    final snapshot = await _firestore
        .collection('reservations')
        .where('farmer_name', isEqualTo: farmerName)
        .get();
    final reservations = snapshot.docs
        .map((doc) =>
            Reservation.fromMap({...doc.data(), 'id': doc.data()['id']}))
        .toList();
    reservations.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    return reservations;
  }

  Future<List<Reservation>> getPendingReservations() async {
    final snapshot = await _firestore
        .collection('reservations')
        .where('status', isEqualTo: 'Pending')
        .orderBy('id', descending: true)
        .get();
    return snapshot.docs
        .map((doc) =>
            Reservation.fromMap({...doc.data(), 'id': doc.data()['id']}))
        .toList();
  }

  Future<int> updateReservationStatus(int id, String status) async {
    await _firestore.collection('reservations').doc(id.toString()).update({
      'status': status,
    });
    return 1;
  }

  Future<bool> isEquipmentAvailable(
      int equipmentId, DateTime startDate, DateTime endDate) async {
    final snapshot = await _firestore
        .collection('reservations')
        .where('equipment_id', isEqualTo: equipmentId)
        .where('status', whereIn: ['Approved', 'Pending']).get();

    final reservations = snapshot.docs
        .map((doc) =>
            Reservation.fromMap({...doc.data(), 'id': doc.data()['id']}))
        .toList();

    for (final reservation in reservations) {
      final existingStart = reservation.reservationDate;
      final existingEnd = reservation.returnDate;
      final overlaps =
          existingStart.isBefore(endDate) && existingEnd.isAfter(startDate) ||
              existingStart.isAtSameMomentAs(endDate) ||
              existingEnd.isAtSameMomentAs(startDate);
      if (overlaps) {
        return false;
      }
    }

    return true;
  }

  Future<int> insertBorrowingHistory(BorrowingHistory history) async {
    final id = history.id ?? _generateId();
    final data = history.toMap();
    data['id'] = id;
    await _firestore
        .collection('borrowing_history')
        .doc(id.toString())
        .set(data);
    return id;
  }

  Future<List<BorrowingHistory>> getAllBorrowingHistory() async {
    final snapshot = await _firestore
        .collection('borrowing_history')
        .orderBy('id', descending: true)
        .get();
    return snapshot.docs
        .map((doc) =>
            BorrowingHistory.fromMap({...doc.data(), 'id': doc.data()['id']}))
        .toList();
  }

  Future<List<BorrowingHistory>> getBorrowingHistoryByFarmer(
      String farmerName) async {
    final snapshot = await _firestore
        .collection('borrowing_history')
        .where('farmer_name', isEqualTo: farmerName)
        .orderBy('id', descending: true)
        .get();
    return snapshot.docs
        .map((doc) =>
            BorrowingHistory.fromMap({...doc.data(), 'id': doc.data()['id']}))
        .toList();
  }

  Future<int> insertDamageReport(DamageReport report) async {
    final id = report.id ?? _generateId();
    final data = report.toMap();
    data['id'] = id;
    await _firestore.collection('damage_reports').doc(id.toString()).set(data);
    return id;
  }

  Future<List<DamageReport>> getAllDamageReports() async {
    final snapshot = await _firestore
        .collection('damage_reports')
        .orderBy('id', descending: true)
        .get();
    return snapshot.docs
        .map((doc) =>
            DamageReport.fromMap({...doc.data(), 'id': doc.data()['id']}))
        .toList();
  }

  Future<List<DamageReport>> getDamageReportsByReporter(String reporter) async {
    final snapshot = await _firestore
        .collection('damage_reports')
        .where('reported_by', isEqualTo: reporter)
        .orderBy('id', descending: true)
        .get();
    return snapshot.docs
        .map((doc) =>
            DamageReport.fromMap({...doc.data(), 'id': doc.data()['id']}))
        .toList();
  }

  Future<int> updateRepairStatus(int id, String status) async {
    await _firestore.collection('damage_reports').doc(id.toString()).update({
      'repair_status': status,
    });
    return 1;
  }

  Future<int> getEquipmentCount() async {
    final snapshot = await _firestore.collection('equipment').get();
    return snapshot.size;
  }

  Future<int> getTotalReservations() async {
    final snapshot = await _firestore.collection('reservations').get();
    return snapshot.size;
  }

  Future<int> getPendingReservationsCount() async {
    final snapshot = await _firestore
        .collection('reservations')
        .where('status', isEqualTo: 'Pending')
        .get();
    return snapshot.size;
  }

  Future<int> getAvailableEquipmentCount() async {
    final snapshot = await _firestore
        .collection('equipment')
        .where('availability_status', isEqualTo: 'Available')
        .get();
    return snapshot.size;
  }

  Future<int> getDamagedEquipmentCount() async {
    final snapshot = await _firestore
        .collection('damage_reports')
        .where('repair_status', isNotEqualTo: 'Repaired')
        .get();
    return snapshot.size;
  }

  Future<void> _insertSampleData() async {
    final equipmentCollection = _firestore.collection('equipment');
    final now = DateTime.now().millisecondsSinceEpoch;

    await equipmentCollection.doc((now + 1).toString()).set({
      'id': now + 1,
      'equipment_name': 'Rice Thresher',
      'category': 'Harvesting',
      'description': 'Portable rice thresher machine',
      'availability_status': 'Available',
      'condition_status': 'Good',
      'location': 'Brgy. Poblacion',
      'image_path': null,
      'owner_name': 'Cooperative A',
    });

    await equipmentCollection.doc((now + 2).toString()).set({
      'id': now + 2,
      'equipment_name': 'Hand Tractor',
      'category': 'Land Preparation',
      'description': 'Walking type tractor for plowing',
      'availability_status': 'Available',
      'condition_status': 'Good',
      'location': 'Brgy. San Isidro',
      'image_path': null,
      'owner_name': 'Cooperative B',
    });
  }
}
