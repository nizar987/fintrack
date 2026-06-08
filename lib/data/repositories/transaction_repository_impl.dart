import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fpdart/fpdart.dart';

import '../../core/errors/failure.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/local/hive_cache_datasource.dart';
import '../datasources/remote/firestore_transaction_datasource.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final FirestoreTransactionDataSource _remoteDataSource;
  final HiveCacheDataSource _localDataSource;
  final Connectivity _connectivity;

  TransactionRepositoryImpl({
    required FirestoreTransactionDataSource remoteDataSource,
    required HiveCacheDataSource localDataSource,
    Connectivity? connectivity,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _connectivity = connectivity ?? Connectivity();

  @override
  Future<Either<Failure, List<Transaction>>> getTransactions(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final connectivityResult = await _connectivity.checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      // Offline: return cached data
      final cached = _localDataSource.getCachedTransactions(userId);
      if (cached.isEmpty) {
        return const Left(CacheFailure(message: 'No cached transactions available'));
      }
      return Right(cached.map((m) => m.toDomain()).toList());
    }

    // Online: fetch from Firestore and cache
    final result = await _remoteDataSource.getTransactions(userId, startDate: startDate, endDate: endDate);
    return result.fold(
      (failure) {
        // Fallback to cache on server error
        final cached = _localDataSource.getCachedTransactions(userId);
        if (cached.isNotEmpty) {
          return Right(cached.map((m) => m.toDomain()).toList());
        }
        return Left(failure);
      },
      (transactions) {
        // Cache the results
        final models = transactions.map((t) => TransactionModel.fromDomain(t)).toList();
        _localDataSource.cacheTransactions(userId, models);
        return Right(transactions);
      },
    );
  }

  @override
  Future<Either<Failure, Transaction>> addTransaction(Transaction transaction) {
    return _remoteDataSource.addTransaction(transaction);
  }

  @override
  Future<Either<Failure, Transaction>> updateTransaction(Transaction transaction) {
    return _remoteDataSource.updateTransaction(transaction);
  }

  @override
  Future<Either<Failure, void>> deleteTransaction(String id) {
    return _remoteDataSource.deleteTransaction(id);
  }

  @override
  Stream<Either<Failure, List<Transaction>>> watchTransactions(String userId) {
    return _remoteDataSource.watchTransactions(userId);
  }
}
