import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction.freezed.dart';

enum TransactionType { income, expense, transfer }

enum TransactionCategory {
  food, transport, housing, utilities, entertainment, 
  health, education, shopping, personal, salary, 
  investment, other
}

@freezed
class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required String userId,
    required String accountId,
    String? targetAccountId, // For transfers
    required double amount,
    required TransactionType type,
    required TransactionCategory category,
    required String title,
    String? notes,
    required DateTime date,
    required DateTime createdAt,
    List<String>? tags,
    String? receiptUrl,
  }) = _Transaction;
}
