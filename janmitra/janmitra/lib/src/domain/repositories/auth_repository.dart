import 'package:janmitra_ai/src/domain/entities/user_profile.dart';

abstract class AuthRepository {
  Stream<UserProfile?> authStateChanges();
  Future<UserProfile?> signInWithGoogle();
  Future<void> signInWithPhone(String phoneNumber);
  Future<UserProfile?> signInAnonymously();
  Future<void> signOut();
}
