import 'package:hive_flutter/hive_flutter.dart';

class HiveSetup {
  static Future<void> init() async {
    await Hive.openBox('settings');
    await Hive.openBox('transactions_cache');
    await Hive.openBox('accounts_cache');
  }
}
