import 'package:ciber_parte_full/features/auth/model/auth_model.dart';
import 'package:ciber_parte_full/features/auth/view_model/auth_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final goRouterNotifierProvider = ChangeNotifierProvider<GoRouterNotifier>((ref) {
  final authNotifier = ref.read(authProvider.notifier);
  return GoRouterNotifier(authNotifier);
  
});


class GoRouterNotifier extends ChangeNotifier {
  final AuthNotifier _authNotifier;

  AuthStatus _authStatus = AuthStatus.checking;
  User? _user;

  GoRouterNotifier(this._authNotifier) {
    _authNotifier.addListener((state) {
        print("📡 GoRouterNotifier listener: auth=${state.authStatus}, user=${state.user}");
      _authStatus = state.authStatus;
      _user = state.user;
      notifyListeners();
    });
  }

  AuthStatus get authStatus => _authStatus;
  User? get user => _user;
}



