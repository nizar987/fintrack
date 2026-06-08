import 'package:fpdart/fpdart.dart';
import '../../core/errors/failure.dart';
import '../entities/account.dart';

abstract class AccountRepository {
  Future<Either<Failure, List<Account>>> getAccounts(String userId);
  Future<Either<Failure, Account>> createAccount(Account account);
  Future<Either<Failure, Account>> updateAccount(Account account);
  Future<Either<Failure, void>> deleteAccount(String id);
  Stream<Either<Failure, List<Account>>> watchAccounts(String userId);
}
