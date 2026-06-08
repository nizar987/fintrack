import 'package:fpdart/fpdart.dart';
import '../../../core/errors/failure.dart';
import '../../entities/transaction.dart';
import '../../repositories/transaction_repository.dart';

class GetTransactionsUseCase {
  final TransactionRepository repository;

  GetTransactionsUseCase(this.repository);

  Future<Either<Failure, List<Transaction>>> call(String userId, {DateTime? startDate, DateTime? endDate}) async {
    return repository.getTransactions(userId, startDate: startDate, endDate: endDate);
  }
}
