import 'package:ciber_parte_full/core/app_restart/app_restart_provider.dart';
import 'package:ciber_parte_full/core/local_auth/local_auth_provider.dart';
import 'package:ciber_parte_full/core/storage/shared_prefs_service.dart';
import 'package:ciber_parte_full/core/storage/shared_provider.dart';
import 'package:ciber_parte_full/features/auth/model/auth_model.dart';
import 'package:ciber_parte_full/features/auth/repository/auth_repository.dart';
import 'package:ciber_parte_full/features/auth/view_model/auth_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final sharedPrefsService = SharedPrefsService();
  return AuthNotifier(
    ref: ref,
    authRepository: authRepository,
    sharedPrefsService: sharedPrefsService,
  );
});

enum AuthStatus { checking, authenticated, notAuthenticated }

class AuthState {
  final AuthStatus authStatus;
  final User? user;
  final String? errorMessage;

  AuthState({
    this.authStatus = AuthStatus.checking,
    this.user,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? authStatus,
    User? user,
    String? errorMessage,
  }) {
    return AuthState(
      authStatus: authStatus ?? this.authStatus,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository authRepository;
  final SharedPrefsService sharedPrefsService;
  final Ref ref;

  AuthNotifier({
    required this.ref,
    required this.authRepository,
    required this.sharedPrefsService,
  }) : super(AuthState()) {
    checkAuthStatus();
  }

  Future<void> loginUser(String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final loginResponse = await authRepository.login(username, password);
      await sharedPrefsService.saveToken(loginResponse.token);
      await sharedPrefsService.saveUserInfo(
        id: loginResponse.user.id.toString(),
        idStaff: loginResponse.user.idStaff.toString(),
        name: loginResponse.user.nombre,
        grade: loginResponse.user.grado,
        role: loginResponse.user.role,
        departmentId: loginResponse.user.departamentoId.toString(),
        department: loginResponse.user.departamento,
        status: loginResponse.user.status ? '1' : '0',
        changePassword: loginResponse.user.forcePasswordChange ? '1' : '0',
      );

      ref.invalidate(userInfoProvider);

      _setLoggedUser(loginResponse);
    } catch (e) {
      state = AuthState(
        authStatus: AuthStatus.notAuthenticated,
        user: null,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> checkAuthStatus() async {
    await Future.delayed(const Duration(milliseconds: 800));
    final token = await sharedPrefsService.getToken();
    if (token == null) {
      state = AuthState(authStatus: AuthStatus.notAuthenticated);
      return;
    }

    final info = await sharedPrefsService.getUserInfo();
    print("🔎 Datos recuperados desde SharedPrefs: $info");
    if (info['id'] == null) {
      state = AuthState(authStatus: AuthStatus.notAuthenticated);
      return;
    }

    final localAuth = ref.read(localAuthServiceProvider);
    final enabled = await localAuth.getBiometricsEnabled();

    if (enabled) {
      final ok = await localAuth.authenticate(
        reason: 'Verifica tu identidad para abrir la aplicación',
      );
      if (!ok) {
        ref.read(lockRequiredProvider.notifier).state =
            true;
        return;
      }
      ref.read(lockRequiredProvider.notifier).state = false;
    }
    final user = User(
      id: int.parse(info['id'] ?? '0'),
      idStaff: int.tryParse(info['id_staff'] ?? '0') ?? 0,
      nombre: info['name'] ?? '',
      grado: info['grade'] ?? '',
      role: info['role'] ?? '',
      departamentoId: int.tryParse(info['department_id'] ?? '0') ?? 0,
      departamento: info['department'] ?? '',
      status: (info['status'] ?? '0') == '1',
      forcePasswordChange: (info['changePassword'] ?? '0') == '1',
    );
    state = AuthState(authStatus: AuthStatus.authenticated, user: user);
  }

  void _setLoggedUser(LoginResponse loginResponse) {
    state = AuthState(
      user: loginResponse.user,
      authStatus: AuthStatus.authenticated,
    );
  }

  Future<void> logout([String? message]) async {
    try {
      await authRepository.logout();
    } catch (e) {
      print('Error logout backend: $e');
    }

    await sharedPrefsService.clearAll();

    ref.read(appRestartProvider).call();

    ref.invalidate(userInfoProvider);

    state = AuthState(
      authStatus: AuthStatus.notAuthenticated,
      user: null,
      errorMessage: message,
    );
  }

  Future<void> updatePasswordLocally() async {
    await sharedPrefsService.saveUserInfo(
      id: state.user!.id.toString(),
      idStaff: state.user!.idStaff.toString(),
      name: state.user!.nombre,
      grade: state.user!.grado,
      role: state.user!.role,
      departmentId: state.user!.departamentoId.toString(),
      department: state.user!.departamento,
      status: state.user!.status ? '1' : '0',
      changePassword: '0',
    );

    final updatedUser = state.user?.copyWith(forcePasswordChange: false);
    state = state.copyWith(user: updatedUser);
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}
