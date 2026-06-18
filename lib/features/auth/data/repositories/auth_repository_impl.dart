import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:belanjabunda/features/auth/data/models/user_model.dart';
import 'package:belanjabunda/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final firebase.FirebaseAuth _firebaseAuth = firebase.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<UserModel?> getCurrentUser() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) return null;

    final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!, firebaseUser.uid);
    }

    // Auto-create profile in Firestore if it doesn't exist
    final user = UserModel(
      uid: firebaseUser.uid,
      fullName: firebaseUser.displayName ?? (firebaseUser.email?.split('@').first ?? 'Pelanggan'),
      phoneNumber: firebaseUser.phoneNumber ?? '',
      email: firebaseUser.email ?? '',
      photoUrl: firebaseUser.photoURL ?? '',
      role: 'customer',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _firestore.collection('users').doc(firebaseUser.uid).set(user.toMap());
    return user;
  }

  @override
  Future<UserModel> loginWithEmailAndPassword(String email, String password) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;

    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!, uid);
    }

    // Auto-create profile in Firestore if it doesn't exist
    final firebaseUser = credential.user!;
    final user = UserModel(
      uid: uid,
      fullName: firebaseUser.displayName ?? email.split('@').first,
      phoneNumber: firebaseUser.phoneNumber ?? '',
      email: email,
      photoUrl: firebaseUser.photoURL ?? '',
      role: 'customer',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _firestore.collection('users').doc(uid).set(user.toMap());
    return user;
  }

  @override
  Future<UserModel> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String role,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;

    final user = UserModel(
      uid: uid,
      fullName: fullName,
      phoneNumber: phoneNumber,
      email: email,
      photoUrl: '',
      role: role,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _firestore.collection('users').doc(uid).set(user.toMap());
    return user;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  @override
  Future<UserModel?> signInWithGoogle() async {
    firebase.UserCredential userCredential;
    
    if (kIsWeb) {
      final googleProvider = firebase.GoogleAuthProvider();
      googleProvider.addScope('email');
      googleProvider.addScope('profile');
      userCredential = await _firebaseAuth.signInWithPopup(googleProvider);
    } else {
      final GoogleSignIn googleSignIn = GoogleSignIn.instance;
      GoogleSignInAccount? googleUser;
      try {
        googleUser = await googleSignIn.authenticate();
      } catch (e) {
        return null;
      }

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final firebase.AuthCredential credential = firebase.GoogleAuthProvider.credential(
        accessToken: null,
        idToken: googleAuth.idToken,
      );

      userCredential = await _firebaseAuth.signInWithCredential(credential);
    }

    final firebase.User? firebaseUser = userCredential.user;
    if (firebaseUser == null) return null;

    final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!, firebaseUser.uid);
    }

    final user = UserModel(
      uid: firebaseUser.uid,
      fullName: firebaseUser.displayName ?? 'Pelanggan Google',
      phoneNumber: firebaseUser.phoneNumber ?? '',
      email: firebaseUser.email ?? '',
      photoUrl: firebaseUser.photoURL ?? '',
      role: 'customer',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _firestore.collection('users').doc(firebaseUser.uid).set(user.toMap());
    return user;
  }
}
