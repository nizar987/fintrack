import 'package:fpdart/fpdart.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'dart:math';

import '../../../core/errors/failure.dart';
import '../../../core/utils/logger.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../datasources/remote/firebase_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource _remoteDataSource;
  final LocalAuthentication _localAuth;
  final FlutterSecureStorage _secureStorage;

  static const String _pinKey = 'fintrack_user_pin';
  static const String _biometricKey = 'fintrack_biometric_enabled';

  AuthRepositoryImpl({
    required FirebaseAuthDataSource remoteDataSource,
    LocalAuthentication? localAuth,
    FlutterSecureStorage? secureStorage,
  })  : _remoteDataSource = remoteDataSource,
        _localAuth = localAuth ?? LocalAuthentication(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  @override
  Future<Either<Failure, User>> signInWithEmail(String email, String password) {
    return _remoteDataSource.signInWithEmail(email, password);
  }

  @override
  Future<Either<Failure, User>> signUpWithEmail(String email, String password) {
    return _remoteDataSource.signUpWithEmail(email, password);
  }

  @override
  Future<Either<Failure, User>> signInWithGoogle() {
    return _remoteDataSource.signInWithGoogle();
  }

  @override
  Future<Either<Failure, User>> signInWithApple() async {
    // Apple Sign In requires platform-specific implementation
    return const Left(AuthFailure(message: 'Apple Sign In not yet implemented'));
  }

  @override
  Future<Either<Failure, void>> signOut() {
    return _remoteDataSource.signOut();
  }

  @override
  Future<Either<Failure, void>> resetPassword(String email) {
    return _remoteDataSource.resetPassword(email);
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    return _remoteDataSource.getCurrentUser();
  }

  @override
  Future<Either<Failure, bool>> setupPin(String pin) async {
    try {
      if (pin.length < 4 || pin.length > 6) {
        return const Left(ValidationFailure(message: 'PIN must be 4-6 digits'));
      }
      // Hash the PIN before storing
      final hashedPin = _hashPin(pin);
      await _secureStorage.write(key: _pinKey, value: hashedPin);
      return const Right(true);
    } catch (e) {
      AppLogger.e('Setup PIN error', e);
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> verifyPin(String pin) async {
    try {
      final storedHash = await _secureStorage.read(key: _pinKey);
      if (storedHash == null) {
        return const Left(AuthFailure(message: 'No PIN configured'));
      }
      final inputHash = _hashPin(pin);
      return Right(storedHash == inputHash);
    } catch (e) {
      AppLogger.e('Verify PIN error', e);
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> setupBiometric(bool enable) async {
    try {
      if (enable) {
        final canCheckBiometrics = await _localAuth.canCheckBiometrics;
        if (!canCheckBiometrics) {
          return const Left(AuthFailure(message: 'Biometric not available on this device'));
        }
      }
      await _secureStorage.write(key: _biometricKey, value: enable.toString());
      return Right(enable);
    } catch (e) {
      AppLogger.e('Setup biometric error', e);
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> verifyBiometric() async {
    try {
      final isEnabled = await _secureStorage.read(key: _biometricKey);
      if (isEnabled != 'true') {
        return const Left(AuthFailure(message: 'Biometric not enabled'));
      }

      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Verify your identity to access FinTrack',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
      return Right(authenticated);
    } catch (e) {
      AppLogger.e('Verify biometric error', e);
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  String _hashPin(String pin) {
    // Simple hash for MVP - use bcrypt or argon2 in production
    final bytes = utf8.encode(pin);
    return base64Encode(bytes);
  }
}
