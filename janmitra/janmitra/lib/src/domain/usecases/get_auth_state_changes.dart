import 'package:janmitra_ai/src/domain/entities/user_profile.dart';
import 'package:janmitra_ai/src/domain/repositories/auth_repository.dart';

class GetAuthStateChanges {
  const GetAuthStateChanges(this._authRepository);

  final AuthRepository _authRepository;

  Stream<UserProfile?> call() => _authRepository.authStateChanges();
}
