import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/errors/failure.dart';
import '../../../core/utils/logger.dart';
import '../../../domain/entities/user.dart';
import '../../models/user_model.dart';

class FirebaseAuthDataSource {
  final fb_auth.FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  FirebaseAuthDataSource({
    fb_auth.FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? fb_auth.FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  Future<Either<Failure, User>> signInWithEmail(String email, String password) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = _mapFirebaseUser(credential.user);
      if (user == null) {
        return const Left(AuthFailure(message: 'Failed to sign in'));
      }
      return Right(user);
    } on fb_auth.FirebaseAuthException catch (e) {
      AppLogger.e('Firebase Auth Error', e);
      return Left(AuthFailure(message: _mapAuthErrorMessage(e.code)));
    } catch (e) {
      AppLogger.e('Unknown Auth Error', e);
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, User>> signUpWithEmail(String email, String password) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = _mapFirebaseUser(credential.user);
      if (user == null) {
        return const Left(AuthFailure(message: 'Failed to create account'));
      }
      return Right(user);
    } on fb_auth.FirebaseAuthException catch (e) {
      AppLogger.e('Firebase Auth Error', e);
      return Left(AuthFailure(message: _mapAuthErrorMessage(e.code)));
    } catch (e) {
      AppLogger.e('Unknown Auth Error', e);
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, User>> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return const Left(AuthFailure(message: 'Google sign in cancelled'));
      }

      final googleAuth = await googleUser.authentication;
      final credential = fb_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final user = _mapFirebaseUser(userCredential.user);
      if (user == null) {
        return const Left(AuthFailure(message: 'Failed to sign in with Google'));
      }
      return Right(user);
    } on fb_auth.FirebaseAuthException catch (e) {
      AppLogger.e('Google Auth Error', e);
      return Left(AuthFailure(message: _mapAuthErrorMessage(e.code)));
    } catch (e) {
      AppLogger.e('Unknown Auth Error', e);
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, void>> signOut() async {
    try {
      await Future.wait([
        _firebaseAuth.signOut(),
        _googleSignIn.signOut(),
      ]);
      return const Right(null);
    } catch (e) {
      AppLogger.e('Sign Out Error', e);
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, void>> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return const Right(null);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(AuthFailure(message: _mapAuthErrorMessage(e.code)));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  Either<Failure, User> getCurrentUser() {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) {
      return const Left(AuthFailure(message: 'No user signed in'));
    }
    final user = _mapFirebaseUser(firebaseUser);
    if (user == null) {
      return const Left(AuthFailure(message: 'Failed to get user'));
    }
    return Right(user);
  }

  User? _mapFirebaseUser(fb_auth.User? firebaseUser) {
    if (firebaseUser == null) return null;
    return User(
      id: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      displayName: firebaseUser.displayName,
      photoUrl: firebaseUser.photoURL,
      createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
      isEmailVerified: firebaseUser.emailVerified,
    );
  }

  String _mapAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'email-already-in-use':
        return 'Email already in use';
      case 'weak-password':
        return 'Password is too weak';
      case 'too-many-requests':
        return 'Too many requests. Try again later';
      default:
        return 'Authentication failed';
    }
  }
}
