import 'package:firebase_auth/firebase_auth.dart';
import 'package:janmitra_ai/src/data/models/user_profile_model.dart';

class FirebaseAuthDataSource {
  FirebaseAuthDataSource(this._firebaseAuth);

  final FirebaseAuth _firebaseAuth;

  Stream<UserProfileModel?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map(_mapUser);
  }

  Future<UserProfileModel?> signInAnonymously() async {
    final UserCredential credential = await _firebaseAuth.signInAnonymously();
    return _mapUser(credential.user);
  }

  Future<void> signOut() => _firebaseAuth.signOut();

  UserProfileModel? _mapUser(User? user) {
    if (user == null) {
      return null;
    }

    return UserProfileModel(
      uid: user.uid,
      displayName: user.displayName ?? 'Citizen',
      role: 'citizen',
    );
  }
}
