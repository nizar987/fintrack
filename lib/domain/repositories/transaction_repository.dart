import 'package:fpdart/fpdart.dart';
import '../../core/errors/failure.dart';
import '../entities/transaction.dart';

abstract class TransactionRepository {
  Future<Either<Failure, List<Transaction>>> getTransactions(String userId, {DateTime? startDate, DateTime? endDate});
  Future<Either<Failure, Transaction>> addTransaction(Transaction transaction);
  Future<Either<Failure, Transaction>> updateTransaction(Transaction transaction);
  Future<Either<Failure, void>> deleteTransaction(String id);
  Stream<Either<Failure, List<Transaction>>> watchTransactions(String userId);
}
