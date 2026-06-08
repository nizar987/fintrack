import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

@freezed
class Failure with _$Failure {
  const factory Failure.server({required String message, int? code}) = ServerFailure;
  const factory Failure.network({required String message}) = NetworkFailure;
  const factory Failure.cache({required String message}) = CacheFailure;
  const factory Failure.auth({required String message}) = AuthFailure;
  const factory Failure.validation({required String message}) = ValidationFailure;
  const factory Failure.unknown({required String message}) = UnknownFailure;
}
