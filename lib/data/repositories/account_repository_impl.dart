import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fpdart/fpdart.dart';

import '../../core/errors/failure.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/local/hive_cache_datasource.dart';
import '../datasources/remote/firestore_account_datasource.dart';
import '../models/account_model.dart';

class AccountRepositoryImpl implements AccountRepository {
  final FirestoreAccountDataSource _remoteDataSource;
  final HiveCacheDataSource _localDataSource;
  final Connectivity _connectivity;

  AccountRepositoryImpl({
    required FirestoreAccountDataSource remoteDataSource,
    required HiveCacheDataSource localDataSource,
    Connectivity? connectivity,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _connectivity = connectivity ?? Connectivity();

  @override
  Future<Either<Failure, List<Account>>> getAccounts(String userId) async {
    final connectivityResult = await _connectivity.checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      final cached = _localDataSource.getCachedAccounts(userId);
      if (cached.isEmpty) {
        return const Left(CacheFailure(message: 'No cached accounts available'));
      }
      return Right(cached.map((m) => m.toDomain()).toList());
    }

    final result = await _remoteDataSource.getAccounts(userId);
    return result.fold(
      (failure) {
        final cached = _localDataSource.getCachedAccounts(userId);
        if (cached.isNotEmpty) {
          return Right(cached.map((m) => m.toDomain()).toList());
        }
        return Left(failure);
      },
      (accounts) {
        final models = accounts.map((a) => AccountModel.fromDomain(a)).toList();
        _localDataSource.cacheAccounts(userId, models);
        return Right(accounts);
      },
    );
  }

  @override
  Future<Either<Failure, Account>> createAccount(Account account) {
    return _remoteDataSource.createAccount(account);
  }

  @override
  Future<Either<Failure, Account>> updateAccount(Account account) {
    return _remoteDataSource.updateAccount(account);
  }

  @override
  Future<Either<Failure, void>> deleteAccount(String id) {
    return _remoteDataSource.deleteAccount(id);
  }

  @override
  Stream<Either<Failure, List<Account>>> watchAccounts(String userId) {
    return _remoteDataSource.watchAccounts(userId);
  }
}
