import 'package:ciber_parte_full/config/router/app_router_notifier.dart';
import 'package:ciber_parte_full/core/local_auth/local_auth_provider.dart';
import 'package:ciber_parte_full/features/auth/view/change_password_screen.dart';
import 'package:ciber_parte_full/features/auth/view/check_auth_status_screen.dart';
import 'package:ciber_parte_full/features/auth/view/lock_screen.dart';
import 'package:ciber_parte_full/features/auth/view/login_screen.dart';
import 'package:ciber_parte_full/features/auth/view_model/auth_provider.dart';
import 'package:ciber_parte_full/features/configpdf/view/config_pdf_screen.dart';
import 'package:ciber_parte_full/features/detection/view/detection_screen.dart';
import 'package:ciber_parte_full/features/estados/view/estado_list_screen.dart';
import 'package:ciber_parte_full/features/parte_detallado/view/parte_detallado_screen.dart';
import 'package:ciber_parte_full/features/partes/view/new_parte_screen.dart';
import 'package:ciber_parte_full/features/partes/view/parte_resumen_screen.dart';
import 'package:ciber_parte_full/features/partes/view/partes_screen.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final goRouterProvider = Provider((ref) {
  final goRouterNotifier = ref.watch(goRouterNotifierProvider);
  final user = goRouterNotifier.user;
  final lockRequired = ref.watch(lockRequiredProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: goRouterNotifier,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const CheckAuthStatusScreen(),
      ),

      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/lock', builder: (_, __) => const LockScreen()),

      GoRoute(path: '/', builder: (context, state) => PartesScreen()),
      GoRoute(
        path: '/detection',
        builder: (context, state) => DetectionScreen(),
      ),

      GoRoute(
        path: '/new-parte',
        builder: (context, state) => const NewParteScreen(),
      ),

      GoRoute(
        path: '/new-parte/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return NewParteScreen(parteId: id);
        },
      ),

      GoRoute(
        path: '/parte/:id/detallado',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return ParteDetalladoScreen(parteId: id);
        },
      ),

      GoRoute(
        path: '/parte/:id/resumen',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          final approved = (state.extra as bool?) ?? false;
          return ParteResumenScreen(parteId: id, approved: approved);
        },
      ),
      GoRoute(
        path: '/estados',
        builder: (context, state) {
          final depIdStr = state.uri.queryParameters['departamentoId'];
          final int departamentoId = int.parse(depIdStr!);
          return EstadoListScreen(departamentoId: departamentoId);
        },
      ),

      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/tablas',
        builder: (context, state) => const ConfigScreen(),
      ),
    ],
    redirect: (context, state) {
      final isGoingTo = state.uri.toString();
      final authStatus = goRouterNotifier.authStatus;
      print(
        "🔎 Redirect: authStatus=$authStatus, user=$user, forceChange=${user?.forcePasswordChange}",
      );

      if (isGoingTo == '/splash' && authStatus == AuthStatus.checking) {
        return null;
      }

      if (authStatus == AuthStatus.notAuthenticated) {
        if (isGoingTo == '/login') {
          return null;
        }

        return '/login';
      }

      if (authStatus == AuthStatus.authenticated) {
        if (user == null) return null;

        if (user.forcePasswordChange && isGoingTo != '/change-password') {
          return '/change-password';
        }

        if (isGoingTo == '/login' || isGoingTo == '/splash') {
          return '/';
        }
      }

      return null;
    },
  );
});
