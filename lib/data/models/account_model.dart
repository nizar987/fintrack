import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/account.dart';

part 'account_model.g.dart';

@JsonSerializable()
class AccountModel {
  final String id;
  final String userId;
  final String name;
  final String type;
  final double balance;
  final String currency;
  final String createdAt;
  final String? bankName;

  AccountModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.balance,
    required this.currency,
    required this.createdAt,
    this.bankName,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) => _$AccountModelFromJson(json);
  Map<String, dynamic> toJson() => _$AccountModelToJson(this);

  factory AccountModel.fromDomain(Account account) {
    return AccountModel(
      id: account.id,
      userId: account.userId,
      name: account.name,
      type: account.type.name,
      balance: account.balance,
      currency: account.currency,
      createdAt: account.createdAt.toIso8601String(),
      bankName: account.bankName,
    );
  }

  Account toDomain() {
    return Account(
      id: id,
      userId: userId,
      name: name,
      type: AccountType.values.firstWhere((e) => e.name == type, orElse: () => AccountType.cash),
      balance: balance,
      currency: currency,
      createdAt: DateTime.parse(createdAt),
      bankName: bankName,
    );
  }
}
