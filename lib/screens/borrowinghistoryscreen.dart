import 'package:flutter/material.dart';
import '../database/databasehelper.dart';
import '../models/borrowinghistory.dart';

class BorrowingHistoryScreen extends StatefulWidget {
  final String? farmerName;
  const BorrowingHistoryScreen({super.key, this.farmerName});

  @override
  State<BorrowingHistoryScreen> createState() => _BorrowingHistoryScreenState();
}

class _BorrowingHistoryScreenState extends State<BorrowingHistoryScreen> {
  final _db = DatabaseHelper.instance;
  List<BorrowingHistory> _history = [];
  bool _isLoading = true;
  String _filterBy = 'All';

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);

    List<BorrowingHistory> history;
    if (widget.farmerName != null) {
      history = await _db.getBorrowingHistoryByFarmer(widget.farmerName!);
    } else {
      history = await _db.getAllBorrowingHistory();
    }

    setState(() {
      _history = history;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Borrowing History'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _filterBy = value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'All', child: Text('All')),
              const PopupMenuItem(value: 'Borrowed', child: Text('Borrowed')),
              const PopupMenuItem(value: 'Completed', child: Text('Completed')),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadHistory,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _history.isEmpty
                ? const Center(child: Text('No borrowing history'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filterBy == 'All'
                        ? _history.length
                        : _history.where((h) => h.status == _filterBy).length,
                    itemBuilder: (context, index) {
                      final filteredList = _filterBy == 'All'
                          ? _history
                          : _history.where((h) => h.status == _filterBy).toList();
                      final item = filteredList[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: item.status == 'Borrowed'
                                ? Colors.orange.withOpacity(0.2)
                                : Colors.green.withOpacity(0.2),
                            child: Icon(
                              item.status == 'Borrowed'
                                  ? Icons.sync
                                  : Icons.check_circle,
                              color: item.status == 'Borrowed'
                                  ? Colors.orange
                                  : Colors.green,
                            ),
                          ),
                          title: Text(item.equipmentName),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Farmer: ${item.farmerName}'),
                              Text('Borrowed: ${item.borrowedDate.toString().split(' ')[0]}'),
                              Text('Returned: ${item.returnedDate.toString().split(' ')[0]}'),
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: item.status == 'Borrowed'
                                      ? Colors.orange.withOpacity(0.2)
                                      : Colors.green.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  item.status,
                                  style: TextStyle(
                                    color: item.status == 'Borrowed'
                                        ? Colors.orange
                                        : Colors.green,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}