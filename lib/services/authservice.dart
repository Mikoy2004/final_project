import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import '../models/user.dart';
import '../database/databasehelper.dart';

class AuthService {
  final _auth = fb_auth.FirebaseAuth.instance;
  final _db = DatabaseHelper.instance;

  Future<User?> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return await _db.getUserByEmail(email);
  }

  Future<int> register(User user) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: user.email,
      password: user.password,
    );

    await credential.user?.updateDisplayName(user.name);

    final profile = User(
      uid: credential.user?.uid,
      name: user.name,
      email: user.email,
      password: '',
      role: user.role,
      accountStatus: user.role == 'farmer' ? 'approved' : 'pending',
    );

    await _db.insertUser(profile);
    await _auth.signOut();
    return 1;
  }

  Future<bool> checkEmailExists(String email) async {
    final methods = await _auth.fetchSignInMethodsForEmail(email);
    return methods.isNotEmpty;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
