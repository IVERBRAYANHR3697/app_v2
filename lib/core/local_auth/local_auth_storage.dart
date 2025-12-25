
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LocalAuthService {
  final _auth = LocalAuthentication();
  final _secure = const FlutterSecureStorage();
  static const _kBiometricsEnabled = 'biometrics_enabled';

  Future<bool> authenticate({String reason = 'Autentícate para continuar'}) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, 
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> setBiometricsEnabled(bool enabled) async {
    await _secure.write(key: _kBiometricsEnabled, value: enabled ? '1' : '0');
  }

  Future<bool> getBiometricsEnabled() async {
    final v = await _secure.read(key: _kBiometricsEnabled);
    return v == '1';
  }

  Future<bool> isLockAvailable() async {
    if (kIsWeb) return false;
    if (!(Platform.isAndroid || Platform.isIOS)) return false;

    final supported = await _auth.isDeviceSupported();
    if (!supported) return false;

    try {
      final biometrics = await _auth.getAvailableBiometrics();
      if (biometrics.isNotEmpty) return true;
      if (Platform.isAndroid) {
        final ok = await _auth.authenticate(
          localizedReason: 'Comprobando disponibilidad de credenciales del dispositivo',
          options: const AuthenticationOptions(
            stickyAuth: false,
            biometricOnly: false,
            useErrorDialogs: false,
          ),
        );
        return ok;
      }

      return false;
    } on PlatformException catch (_) {
      return false;
    }
  }
}
