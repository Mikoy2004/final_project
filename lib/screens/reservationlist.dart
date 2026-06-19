import 'package:flutter/material.dart';
import '../database/databasehelper.dart';
import '../models/reservation.dart';
import '../models/borrowinghistory.dart';

class ReservationList extends StatefulWidget {
  final String? farmerName;
  const ReservationList({super.key, this.farmerName});

  @override
  State<ReservationList> createState() => _ReservationListState();
}

class _ReservationListState extends State<ReservationList> {
  final _db = DatabaseHelper.instance;
  List<Reservation> _reservations = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      List<Reservation> reservations;

      if (widget.farmerName != null) {
        reservations = await _db.getReservationsByFarmer(widget.farmerName!);
      } else {
        reservations = await _db.getAllReservations();
      }

      if (!mounted) return;
      setState(() {
        _reservations = reservations;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to load reservations. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _updateReservationStatus(
      Reservation reservation, String newStatus) async {
    await _db.updateReservationStatus(reservation.id!, newStatus);

    // Update equipment status
    String equipmentStatus;
    if (newStatus == 'Approved') {
      equipmentStatus = 'Borrowed';
    } else if (newStatus == 'Rejected' || newStatus == 'Completed') {
      equipmentStatus = 'Available';
    } else {
      equipmentStatus = 'Reserved';
    }
    await _db.updateEquipmentStatus(reservation.equipmentId, equipmentStatus);

    // Add to borrowing history if approved
    if (newStatus == 'Approved') {
      final history = BorrowingHistory(
        farmerName: reservation.farmerName,
        equipmentId: reservation.equipmentId,
        equipmentName: reservation.equipmentName,
        borrowedDate: reservation.reservationDate,
        returnedDate: reservation.returnDate,
        status: 'Borrowed',
      );
      await _db.insertBorrowingHistory(history);
    }

    // Add to borrowing history if completed
    if (newStatus == 'Completed') {
      final history = BorrowingHistory(
        farmerName: reservation.farmerName,
        equipmentId: reservation.equipmentId,
        equipmentName: reservation.equipmentName,
        borrowedDate: reservation.reservationDate,
        returnedDate: reservation.returnDate,
        status: 'Completed',
      );
      await _db.insertBorrowingHistory(history);
    }

    _loadReservations();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      case 'Completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.farmerName != null ? 'My Reservations' : 'All Reservations'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadReservations,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _buildErrorState()
                : _reservations.isEmpty
                    ? const Center(child: Text('No reservations found'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _reservations.length,
                        itemBuilder: (context, index) {
                          final reservation = _reservations[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        reservation.equipmentName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _getStatusColor(
                                                  reservation.status)
                                              .withOpacity(0.2),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          reservation.status,
                                          style: TextStyle(
                                            color: _getStatusColor(
                                                reservation.status),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text('Farmer: ${reservation.farmerName}'),
                                  Text('Purpose: ${reservation.purpose}'),
                                  Text(
                                      'Reservation: ${reservation.reservationDate.toString().split(' ')[0]}'),
                                  Text(
                                      'Return: ${reservation.returnDate.toString().split(' ')[0]}'),

                                  // Admin actions
                                  if (widget.farmerName == null &&
                                      reservation.status == 'Pending')
                                    Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          TextButton(
                                            onPressed: () =>
                                                _updateReservationStatus(
                                                    reservation, 'Rejected'),
                                            child: const Text('Reject',
                                                style: TextStyle(
                                                    color: Colors.red)),
                                          ),
                                          const SizedBox(width: 8),
                                          ElevatedButton(
                                            onPressed: () =>
                                                _updateReservationStatus(
                                                    reservation, 'Approved'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green,
                                            ),
                                            child: const Text('Approve'),
                                          ),
                                        ],
                                      ),
                                    ),

                                  // Complete button for approved reservations
                                  if (widget.farmerName == null &&
                                      reservation.status == 'Approved')
                                    Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          ElevatedButton(
                                            onPressed: () =>
                                                _updateReservationStatus(
                                                    reservation, 'Completed'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.blue,
                                            ),
                                            child:
                                                const Text('Mark as Completed'),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }

  Widget _buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 120),
        Icon(Icons.error_outline, size: 44, color: Colors.red.shade600),
        const SizedBox(height: 12),
        Text(
          _errorMessage!,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.red.shade700),
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            onPressed: _loadReservations,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ),
      ],
    );
  }
}
