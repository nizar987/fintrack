import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/user.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String createdAt;
  final bool isEmailVerified;
  final bool biometricEnabled;
  final String? pinHash;

  UserModel({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.createdAt,
    required this.isEmailVerified,
    required this.biometricEnabled,
    this.pinHash,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  factory UserModel.fromDomain(User user) {
    return UserModel(
      id: user.id,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoUrl,
      createdAt: user.createdAt.toIso8601String(),
      isEmailVerified: user.isEmailVerified,
      biometricEnabled: user.biometricEnabled,
      pinHash: user.pinHash,
    );
  }

  User toDomain() {
    return User(
      id: id,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      createdAt: DateTime.parse(createdAt),
      isEmailVerified: isEmailVerified,
      biometricEnabled: biometricEnabled,
      pinHash: pinHash,
    );
  }
}
