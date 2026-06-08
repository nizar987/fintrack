import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../data/repositories/transaction_repository_impl.dart';

part 'transaction_provider.g.dart';

@Riverpod(keepAlive: true)
class TransactionList extends _$TransactionList {
  @override
  Future<List<Transaction>> build(String userId, {DateTime? startDate, DateTime? endDate}) async {
    final txRepo = ref.watch(transactionRepositoryProvider);
    final result = await txRepo.getTransactions(userId, startDate: startDate, endDate: endDate);
    return result.fold(
      (failure) => [],
      (transactions) => transactions,
    );
  }

  Future<void> addTransaction(Transaction transaction) async {
    final txRepo = ref.read(transactionRepositoryProvider);
    final result = await txRepo.addTransaction(transaction);
    result.fold(
      (failure) => null,
      (newTx) {
        state = AsyncValue.data([
          newTx,
          ...?state.maybeWhen(data: (txs) => txs, orElse: () => null),
        ]);
      },
    );
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final txRepo = ref.read(transactionRepositoryProvider);
    final result = await txRepo.updateTransaction(transaction);
    result.fold(
      (failure) => null,
      (updatedTx) {
        state = AsyncValue.data([
          ...?state.maybeWhen(
            data: (txs) => txs.map((t) => t.id == updatedTx.id ? updatedTx : t).toList(),
            orElse: () => null,
          ),
        ]);
      },
    );
  }

  Future<void> deleteTransaction(String id) async {
    final txRepo = ref.read(transactionRepositoryProvider);
    final result = await txRepo.deleteTransaction(id);
    result.fold(
      (failure) => null,
      (_) {
        state = AsyncValue.data([
          ...?state.maybeWhen(
            data: (txs) => txs.where((t) => t.id != id).toList(),
            orElse: () => null,
          ),
        ]);
      },
    );
  }
}

@Riverpod(keepAlive: true)
class WatchTransactions extends _$WatchTransactions {
  @override
  Stream<List<Transaction>> build(String userId) async* {
    final txRepo = ref.watch(transactionRepositoryProvider);
    await for (final result in txRepo.watchTransactions(userId)) {
      yield result.fold(
        (failure) => [],
        (transactions) => transactions,
      );
    }
  }
}

@Riverpod(keepAlive: true)
class RecentTransactions extends _$RecentTransactions {
  @override
  Future<List<Transaction>> build(String userId) async {
    final txList = await ref.watch(transactionListProvider(userId).future);
    return txList.take(5).toList();
  }
}

@riverpod
TransactionRepository transactionRepository(TransactionRepositoryRef ref) {
  return TransactionRepositoryImpl();
}
