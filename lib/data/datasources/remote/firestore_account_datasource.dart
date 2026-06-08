import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/errors/failure.dart';
import '../../../core/utils/logger.dart';
import '../../../domain/entities/account.dart';
import '../../models/account_model.dart';

class FirestoreAccountDataSource {
  final FirebaseFirestore _firestore;
  static const String _collection = 'accounts';

  FirestoreAccountDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<Either<Failure, List<Account>>> getAccounts(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();
      final accounts = snapshot.docs
          .map((doc) => AccountModel.fromJson({...doc.data(), 'id': doc.id}).toDomain())
          .toList();
      return Right(accounts);
    } catch (e) {
      AppLogger.e('Firestore get accounts error', e);
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, Account>> createAccount(Account account) async {
    try {
      final model = AccountModel.fromDomain(account);
      final docRef = await _firestore.collection(_collection).add(model.toJson());
      return Right(account.copyWith(id: docRef.id));
    } catch (e) {
      AppLogger.e('Firestore create account error', e);
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, Account>> updateAccount(Account account) async {
    try {
      final model = AccountModel.fromDomain(account);
      await _firestore.collection(_collection).doc(account.id).update(model.toJson());
      return Right(account);
    } catch (e) {
      AppLogger.e('Firestore update account error', e);
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, void>> deleteAccount(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
      return const Right(null);
    } catch (e) {
      AppLogger.e('Firestore delete account error', e);
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Stream<Either<Failure, List<Account>>> watchAccounts(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      try {
        final accounts = snapshot.docs
            .map((doc) => AccountModel.fromJson({...doc.data(), 'id': doc.id}).toDomain())
            .toList();
        return Right<Failure, List<Account>>(accounts);
      } catch (e) {
        return Left<Failure, List<Account>>(ServerFailure(message: e.toString()));
      }
    });
  }
}
