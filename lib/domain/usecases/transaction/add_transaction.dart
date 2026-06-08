import 'package:fpdart/fpdart.dart';
import '../../../core/errors/failure.dart';
import '../../entities/transaction.dart';
import '../../repositories/transaction_repository.dart';

class AddTransactionUseCase {
  final TransactionRepository repository;

  AddTransactionUseCase(this.repository);

  Future<Either<Failure, Transaction>> call(Transaction transaction) async {
    if (transaction.amount <= 0) {
      return const Left(ValidationFailure(message: 'Amount must be greater than zero'));
    }
    if (transaction.title.isEmpty) {
      return const Left(ValidationFailure(message: 'Title cannot be empty'));
    }
    return repository.addTransaction(transaction);
  }
}
