import 'package:fpdart/fpdart.dart';
import '../../core/errors/failure.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class SignInWithEmailUseCase {
  final AuthRepository repository;

  SignInWithEmailUseCase(this.repository);

  Future<Either<Failure, User>> call(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      return const Left(ValidationFailure(message: 'Email and password cannot be empty'));
    }
    return repository.signInWithEmail(email, password);
  }
}
