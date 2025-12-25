
import 'package:ciber_parte_full/core/local_auth/local_auth_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final localAuthServiceProvider = Provider<LocalAuthService>((ref) => LocalAuthService());

final lockSupportFutureProvider = FutureProvider<bool>((ref) async {
  final s = ref.read(localAuthServiceProvider);
  return s.isLockAvailable();
});

final biometricsEnabledFutureProvider = FutureProvider<bool>((ref) async {
  final s = ref.read(localAuthServiceProvider);
  return s.getBiometricsEnabled();
});

final lockRequiredProvider = StateProvider<bool>((ref) => false);
