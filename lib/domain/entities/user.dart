import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

@freezed
class User with _$User {
  const factory User({
    required String id,
    required String email,
    String? displayName,
    String? photoUrl,
    required DateTime createdAt,
    required bool isEmailVerified,
    @Default(false) bool biometricEnabled,
    String? pinHash,
  }) = _User;
}
