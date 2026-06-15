import 'package:belanjabunda/features/auth/data/models/user_model.dart';

abstract class AuthRepository {
  Future<UserModel?> getCurrentUser();
  Future<UserModel> loginWithEmailAndPassword(String email, String password);
  Future<UserModel> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String role,
  });
  Future<void> sendPasswordResetEmail(String email);
  Future<void> signOut();
  Future<UserModel?> signInWithGoogle();
}
