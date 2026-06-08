import 'package:freezed_annotation/freezed_annotation.dart';

part 'account.freezed.dart';

enum AccountType { bank, ewallet, creditCard, cash }

@freezed
class Account with _$Account {
  const factory Account({
    required String id,
    required String userId,
    required String name,
    required AccountType type,
    required double balance,
    required String currency,
    required DateTime createdAt,
    String? bankName,
  }) = _Account;
}
