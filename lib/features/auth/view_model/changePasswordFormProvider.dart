import 'package:ciber_parte_full/features/auth/repository/auth_repository.dart';
import 'package:ciber_parte_full/features/auth/view_model/auth_provider.dart';
import 'package:ciber_parte_full/features/auth/view_model/auth_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:formz/formz.dart';

final changePasswordProvider = StateNotifierProvider.autoDispose<
    ChangePasswordNotifier, ChangePasswordState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final authNotifier = ref.read(authProvider.notifier);
  return ChangePasswordNotifier(
    authRepository: authRepository,
    authNotifier: authNotifier,
  );
});

class ChangePasswordNotifier extends StateNotifier<ChangePasswordState> {
  final AuthRepository authRepository;
  final AuthNotifier authNotifier;

  ChangePasswordNotifier({
    required this.authRepository,
    required this.authNotifier,
  }) : super(ChangePasswordState());

  void onCurrentPasswordChanged(String value) {
    state = state.copyWith(currentPassword: value);
  }

  void onNewPasswordChanged(String value) {
    state = state.copyWith(newPassword: value);
  }

  void onConfirmPasswordChanged(String value) {
    state = state.copyWith(confirmPassword: value);
  }

  Future<void> submit() async {
    if (state.currentPassword.isEmpty ||
        state.newPassword.isEmpty ||
        state.confirmPassword.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Todos los campos son obligatorios',
      );
      return;
    }

    if (state.newPassword != state.confirmPassword) {
      state = state.copyWith(errorMessage: 'Las contraseñas no coinciden');
      return;
    }

    state = state.copyWith(isPosting: true, errorMessage: null, successMessage: null);

    try {
      final response = await authRepository.changePassword(
        currentPassword: state.currentPassword,
        newPassword: state.newPassword,
        confirmPassword: state.confirmPassword,
      );

      // ✅ actualizar AuthNotifier para que ya no fuerce cambio
      await authNotifier.updatePasswordLocally();

      state = state.copyWith(
        isPosting: false,
        successMessage: response.message,
      );
    } catch (e) {
      state = state.copyWith(
        isPosting: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }
}

class ChangePasswordState {
  final String currentPassword;
  final String newPassword;
  final String confirmPassword;
  final bool isPosting;
  final String? errorMessage;
  final String? successMessage;

  ChangePasswordState({
    this.currentPassword = '',
    this.newPassword = '',
    this.confirmPassword = '',
    this.isPosting = false,
    this.errorMessage,
    this.successMessage,
  });

  ChangePasswordState copyWith({
    String? currentPassword,
    String? newPassword,
    String? confirmPassword,
    bool? isPosting,
    String? errorMessage,
    String? successMessage,
  }) {
    return ChangePasswordState(
      currentPassword: currentPassword ?? this.currentPassword,
      newPassword: newPassword ?? this.newPassword,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      isPosting: isPosting ?? this.isPosting,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}
