import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../../data/repositories/account_repository_impl.dart';

part 'account_provider.g.dart';

@Riverpod(keepAlive: true)
class AccountList extends _$AccountList {
  @override
  Future<List<Account>> build(String userId) async {
    final accountRepo = ref.watch(accountRepositoryProvider);
    final result = await accountRepo.getAccounts(userId);
    return result.fold(
      (failure) => [],
      (accounts) => accounts,
    );
  }

  Future<void> addAccount(Account account) async {
    final accountRepo = ref.read(accountRepositoryProvider);
    final result = await accountRepo.createAccount(account);
    result.fold(
      (failure) => null,
      (newAccount) {
        state = AsyncValue.data([
          ...?state.maybeWhen(data: (accounts) => accounts, orElse: () => null),
          newAccount,
        ]);
      },
    );
  }

  Future<void> updateAccount(Account account) async {
    final accountRepo = ref.read(accountRepositoryProvider);
    final result = await accountRepo.updateAccount(account);
    result.fold(
      (failure) => null,
      (updatedAccount) {
        state = AsyncValue.data([
          ...?state.maybeWhen(
            data: (accounts) => accounts.map((a) => a.id == updatedAccount.id ? updatedAccount : a).toList(),
            orElse: () => null,
          ),
        ]);
      },
    );
  }

  Future<void> deleteAccount(String id) async {
    final accountRepo = ref.read(accountRepositoryProvider);
    final result = await accountRepo.deleteAccount(id);
    result.fold(
      (failure) => null,
      (_) {
        state = AsyncValue.data([
          ...?state.maybeWhen(
            data: (accounts) => accounts.where((a) => a.id != id).toList(),
            orElse: () => null,
          ),
        ]);
      },
    );
  }
}

@Riverpod(keepAlive: true)
class WatchAccounts extends _$WatchAccounts {
  @override
  Stream<List<Account>> build(String userId) async* {
    final accountRepo = ref.watch(accountRepositoryProvider);
    await for (final result in accountRepo.watchAccounts(userId)) {
      yield result.fold(
        (failure) => [],
        (accounts) => accounts,
      );
    }
  }
}

@riverpod
AccountRepository accountRepository(AccountRepositoryRef ref) {
  return AccountRepositoryImpl();
}
