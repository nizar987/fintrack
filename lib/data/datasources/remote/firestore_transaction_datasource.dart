import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/errors/failure.dart';
import '../../../core/utils/logger.dart';
import '../../../domain/entities/transaction.dart';
import '../../models/transaction_model.dart';

class FirestoreTransactionDataSource {
  final FirebaseFirestore _firestore;
  static const String _collection = 'transactions';

  FirestoreTransactionDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<Either<Failure, List<Transaction>>> getTransactions(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true);

      if (startDate != null) {
        query = query.where('date', isGreaterThanOrEqualTo: startDate.toIso8601String());
      }
      if (endDate != null) {
        query = query.where('date', isLessThanOrEqualTo: endDate.toIso8601String());
      }

      final snapshot = await query.get();
      final transactions = snapshot.docs
          .map((doc) => TransactionModel.fromJson({...doc.data(), 'id': doc.id}).toDomain())
          .toList();
      return Right(transactions);
    } catch (e) {
      AppLogger.e('Firestore get transactions error', e);
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, Transaction>> addTransaction(Transaction transaction) async {
    try {
      final model = TransactionModel.fromDomain(transaction);
      final docRef = await _firestore.collection(_collection).add(model.toJson());
      return Right(transaction.copyWith(id: docRef.id));
    } catch (e) {
      AppLogger.e('Firestore add transaction error', e);
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, Transaction>> updateTransaction(Transaction transaction) async {
    try {
      final model = TransactionModel.fromDomain(transaction);
      await _firestore.collection(_collection).doc(transaction.id).update(model.toJson());
      return Right(transaction);
    } catch (e) {
      AppLogger.e('Firestore update transaction error', e);
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, void>> deleteTransaction(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
      return const Right(null);
    } catch (e) {
      AppLogger.e('Firestore delete transaction error', e);
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Stream<Either<Failure, List<Transaction>>> watchTransactions(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      try {
        final transactions = snapshot.docs
            .map((doc) => TransactionModel.fromJson({...doc.data(), 'id': doc.id}).toDomain())
            .toList();
        return Right<Failure, List<Transaction>>(transactions);
      } catch (e) {
        return Left<Failure, List<Transaction>>(ServerFailure(message: e.toString()));
      }
    });
  }
}
