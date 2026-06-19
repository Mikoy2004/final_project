import 'package:flutter/material.dart';
import '../database/databasehelper.dart';
import '../models/user.dart';

class AccountManagementScreen extends StatefulWidget {
  final String? currentUserUid;

  const AccountManagementScreen({
    super.key,
    this.currentUserUid,
  });

  @override
  State<AccountManagementScreen> createState() =>
      _AccountManagementScreenState();
}

class _AccountManagementScreenState extends State<AccountManagementScreen> {
  final _db = DatabaseHelper.instance;
  List<User> _approvedUsers = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadApprovedUsers();
  }

  Future<void> _loadApprovedUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final users = await _db.getApprovedAccounts();
      if (!mounted) return;
      setState(() {
        _approvedUsers = users;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to load approved accounts.';
        _isLoading = false;
      });
    }
  }

  Future<void> _confirmDelete(User user) async {
    if (user.uid != null && user.uid == widget.currentUserUid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You cannot delete the account you are using.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete account?'),
        content: Text(
          'This will remove ${user.name} from the approved accounts list.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.delete),
            label: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    try {
      final deleted = await _db.deleteUserAccount(user);
      await _loadApprovedUsers();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            deleted
                ? '${user.name} has been deleted'
                : 'Account was not found.',
          ),
          backgroundColor: deleted ? Colors.green : Colors.orange,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete account: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'Cooperative/Admin';
      case 'lgu':
        return 'LGU Agriculture Staff';
      default:
        return 'Farmer';
    }
  }

  IconData _roleIcon(String role) {
    switch (role) {
      case 'admin':
        return Icons.admin_panel_settings;
      case 'lgu':
        return Icons.badge;
      default:
        return Icons.person;
    }
  }

  Color _roleColor(String role) {
    switch (role) {
      case 'admin':
        return Colors.purple;
      case 'lgu':
        return Colors.blue;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Approved Accounts')),
      body: RefreshIndicator(
        onRefresh: _loadApprovedUsers,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _buildErrorState()
                : _approvedUsers.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: _approvedUsers.length,
                        itemBuilder: (context, index) {
                          final user = _approvedUsers[index];
                          final roleColor = _roleColor(user.role);
                          final isCurrentUser = user.uid != null &&
                              user.uid == widget.currentUserUid;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              leading: CircleAvatar(
                                backgroundColor:
                                    roleColor.withValues(alpha: 0.12),
                                child: Icon(
                                  _roleIcon(user.role),
                                  color: roleColor,
                                ),
                              ),
                              title: Text(
                                user.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(user.email),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Chip(
                                        label: Text(_roleLabel(user.role)),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      if (isCurrentUser)
                                        const Chip(
                                          label: Text('Current account'),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: IconButton(
                                tooltip: 'Delete account',
                                onPressed: isCurrentUser
                                    ? null
                                    : () => _confirmDelete(user),
                                icon: const Icon(Icons.delete),
                                color: Colors.red,
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 120),
        Icon(Icons.people_alt, size: 48, color: Colors.green.shade600),
        const SizedBox(height: 12),
        const Text(
          'No approved accounts found.',
          textAlign: TextAlign.center,
        ),
      ],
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
            onPressed: _loadApprovedUsers,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ),
      ],
    );
  }
}
