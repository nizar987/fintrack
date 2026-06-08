import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/transaction.dart';

part 'transaction_model.g.dart';

@JsonSerializable()
class TransactionModel {
  final String id;
  final String userId;
  final String accountId;
  final String? targetAccountId;
  final double amount;
  final String type;
  final String category;
  final String title;
  final String? notes;
  final String date;
  final String createdAt;
  final List<String>? tags;
  final String? receiptUrl;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.accountId,
    this.targetAccountId,
    required this.amount,
    required this.type,
    required this.category,
    required this.title,
    this.notes,
    required this.date,
    required this.createdAt,
    this.tags,
    this.receiptUrl,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) => _$TransactionModelFromJson(json);
  Map<String, dynamic> toJson() => _$TransactionModelToJson(this);

  factory TransactionModel.fromDomain(Transaction tx) {
    return TransactionModel(
      id: tx.id,
      userId: tx.userId,
      accountId: tx.accountId,
      targetAccountId: tx.targetAccountId,
      amount: tx.amount,
      type: tx.type.name,
      category: tx.category.name,
      title: tx.title,
      notes: tx.notes,
      date: tx.date.toIso8601String(),
      createdAt: tx.createdAt.toIso8601String(),
      tags: tx.tags,
      receiptUrl: tx.receiptUrl,
    );
  }

  Transaction toDomain() {
    return Transaction(
      id: id,
      userId: userId,
      accountId: accountId,
      targetAccountId: targetAccountId,
      amount: amount,
      type: TransactionType.values.firstWhere((e) => e.name == type, orElse: () => TransactionType.expense),
      category: TransactionCategory.values.firstWhere((e) => e.name == category, orElse: () => TransactionCategory.other),
      title: title,
      notes: notes,
      date: DateTime.parse(date),
      createdAt: DateTime.parse(createdAt),
      tags: tags,
      receiptUrl: receiptUrl,
    );
  }
}
