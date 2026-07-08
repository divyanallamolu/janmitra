import 'package:janmitra_ai/src/data/datasources/remote/firebase_auth_datasource.dart';
import 'package:janmitra_ai/src/domain/entities/user_profile.dart';
import 'package:janmitra_ai/src/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._authDataSource);

  final FirebaseAuthDataSource _authDataSource;

  @override
  Stream<UserProfile?> authStateChanges() => _authDataSource.authStateChanges();

  @override
  Future<UserProfile?> signInWithGoogle() async {
    throw UnimplementedError('Google sign-in wiring is added in feature phase.');
  }

  @override
  Future<void> signInWithPhone(String phoneNumber) async {
    throw UnimplementedError('Phone sign-in wiring is added in feature phase.');
  }

  @override
  Future<UserProfile?> signInAnonymously() => _authDataSource.signInAnonymously();

  @override
  Future<void> signOut() => _authDataSource.signOut();
}
