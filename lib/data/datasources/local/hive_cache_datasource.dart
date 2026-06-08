import 'dart:convert';
import 'package:hive/hive.dart';
import '../../../core/utils/logger.dart';
import '../../models/transaction_model.dart';
import '../../models/account_model.dart';

class HiveCacheDataSource {
  static const String _transactionsBox = 'transactions_cache';
  static const String _accountsBox = 'accounts_cache';
  static const String _settingsBox = 'settings';

  // Transaction cache
  Future<void> cacheTransactions(String userId, List<TransactionModel> transactions) async {
    try {
      final box = Hive.box(_transactionsBox);
      final encoded = transactions.map((t) => jsonEncode(t.toJson())).toList();
      await box.put(userId, encoded);
    } catch (e) {
      AppLogger.e('Cache transactions error', e);
    }
  }

  List<TransactionModel> getCachedTransactions(String userId) {
    try {
      final box = Hive.box(_transactionsBox);
      final cached = box.get(userId) as List<dynamic>?;
      if (cached == null) return [];
      return cached
          .cast<String>()
          .map((s) => TransactionModel.fromJson(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } catch (e) {
      AppLogger.e('Get cached transactions error', e);
      return [];
    }
  }

  // Account cache
  Future<void> cacheAccounts(String userId, List<AccountModel> accounts) async {
    try {
      final box = Hive.box(_accountsBox);
      final encoded = accounts.map((a) => jsonEncode(a.toJson())).toList();
      await box.put(userId, encoded);
    } catch (e) {
      AppLogger.e('Cache accounts error', e);
    }
  }

  List<AccountModel> getCachedAccounts(String userId) {
    try {
      final box = Hive.box(_accountsBox);
      final cached = box.get(userId) as List<dynamic>?;
      if (cached == null) return [];
      return cached
          .cast<String>()
          .map((s) => AccountModel.fromJson(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } catch (e) {
      AppLogger.e('Get cached accounts error', e);
      return [];
    }
  }

  // Settings
  Future<void> saveSetting(String key, dynamic value) async {
    final box = Hive.box(_settingsBox);
    await box.put(key, value);
  }

  dynamic getSetting(String key) {
    final box = Hive.box(_settingsBox);
    return box.get(key);
  }

  Future<void> clearAll() async {
    await Hive.box(_transactionsBox).clear();
    await Hive.box(_accountsBox).clear();
  }
}
