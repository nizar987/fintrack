import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';

part 'auth_provider.g.dart';

@Riverpod(keepAlive: true)
class AuthState extends _$AuthState {
  @override
  Future<User?> build() async {
    final authRepo = ref.watch(authRepositoryProvider);
    final result = await authRepo.getCurrentUser();
    return result.fold(
      (failure) => null,
      (user) => user,
    );
  }

  Future<void> signInWithEmail(String email, String password) async {
    state = const AsyncValue.loading();
    final authRepo = ref.read(authRepositoryProvider);
    final result = await authRepo.signInWithEmail(email, password);
    state = result.fold(
      (failure) => AsyncValue.error(failure, StackTrace.current),
      (user) => AsyncValue.data(user),
    );
  }

  Future<void> signUpWithEmail(String email, String password) async {
    state = const AsyncValue.loading();
    final authRepo = ref.read(authRepositoryProvider);
    final result = await authRepo.signUpWithEmail(email, password);
    state = result.fold(
      (failure) => AsyncValue.error(failure, StackTrace.current),
      (user) => AsyncValue.data(user),
    );
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncValue.loading();
    final authRepo = ref.read(authRepositoryProvider);
    final result = await authRepo.signInWithGoogle();
    state = result.fold(
      (failure) => AsyncValue.error(failure, StackTrace.current),
      (user) => AsyncValue.data(user),
    );
  }

  Future<void> signOut() async {
    final authRepo = ref.read(authRepositoryProvider);
    await authRepo.signOut();
    state = const AsyncValue.data(null);
  }

  Future<bool> setupPin(String pin) async {
    final authRepo = ref.read(authRepositoryProvider);
    final result = await authRepo.setupPin(pin);
    return result.fold((failure) => false, (success) => success);
  }

  Future<bool> verifyPin(String pin) async {
    final authRepo = ref.read(authRepositoryProvider);
    final result = await authRepo.verifyPin(pin);
    return result.fold((failure) => false, (success) => success);
  }

  Future<bool> setupBiometric(bool enable) async {
    final authRepo = ref.read(authRepositoryProvider);
    final result = await authRepo.setupBiometric(enable);
    return result.fold((failure) => false, (success) => success);
  }

  Future<bool> verifyBiometric() async {
    final authRepo = ref.read(authRepositoryProvider);
    final result = await authRepo.verifyBiometric();
    return result.fold((failure) => false, (success) => success);
  }
}

@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) {
  return AuthRepositoryImpl();
}
