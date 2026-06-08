import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/transaction.dart';
import 'account_provider.dart';
import 'transaction_provider.dart';
import 'auth_provider.dart';

part 'dashboard_provider.g.dart';

@Riverpod(keepAlive: true)
class DashboardData extends _$DashboardData {
  @override
  Future<DashboardState> build(String userId) async {
    final accounts = await ref.watch(accountListProvider(userId).future);
    final transactions = await ref.watch(transactionListProvider(userId).future);

    final totalBalance = accounts.fold<double>(0, (sum, acc) => sum + acc.balance);
    final totalExpenses = transactions
        .where((tx) => tx.type.name == 'expense')
        .fold<double>(0, (sum, tx) => sum + tx.amount);
    final totalIncome = transactions
        .where((tx) => tx.type.name == 'income')
        .fold<double>(0, (sum, tx) => sum + tx.amount);

    final recentTransactions = transactions.take(5).toList();

    // Expense by category
    final expensesByCategory = <String, double>{};
    for (var tx in transactions.where((t) => t.type.name == 'expense')) {
      final category = tx.category.name;
      expensesByCategory[category] = (expensesByCategory[category] ?? 0) + tx.amount;
    }

    return DashboardState(
      totalBalance: totalBalance,
      totalExpenses: totalExpenses,
      totalIncome: totalIncome,
      accounts: accounts,
      recentTransactions: recentTransactions,
      expensesByCategory: expensesByCategory,
    );
  }
}

class DashboardState {
  final double totalBalance;
  final double totalExpenses;
  final double totalIncome;
  final List<Account> accounts;
  final List<Transaction> recentTransactions;
  final Map<String, double> expensesByCategory;

  DashboardState({
    required this.totalBalance,
    required this.totalExpenses,
    required this.totalIncome,
    required this.accounts,
    required this.recentTransactions,
    required this.expensesByCategory,
  });
}
