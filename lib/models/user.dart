class User {
  final int? id;
  final String? uid;
  final String name;
  final String email;
  final String password;
  final String role; // 'farmer', 'admin', 'lgu'
  final String accountStatus; // 'approved', 'pending', 'rejected'

  User({
    this.id,
    this.uid,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.accountStatus = 'approved',
  });

  Map<String, dynamic> toMap({bool includePassword = false}) {
    final map = {
      'id': id,
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'account_status': accountStatus,
    };
    if (includePassword) {
      map['password'] = password;
    }
    return map;
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      uid: map['uid'],
      name: map['name'],
      email: map['email'],
      password: map['password'] ?? '',
      role: map['role'],
      accountStatus: map['account_status'] ?? 'approved',
    );
  }
}
