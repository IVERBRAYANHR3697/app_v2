import 'package:ciber_parte_full/core/local_auth/local_auth_provider.dart';
import 'package:ciber_parte_full/core/storage/shared_provider.dart';
import 'package:ciber_parte_full/features/auth/view_model/auth_provider.dart';
import 'package:ciber_parte_full/features/shared/widgets/custom_filled_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';

class SideMenu extends ConsumerStatefulWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const SideMenu({super.key, required this.scaffoldKey});

  @override
  SideMenuState createState() => SideMenuState();
}

class SideMenuState extends ConsumerState<SideMenu> {
  final rutas = ['/', '/change-password', '/tablas'];

  int _getIndexFromRoute(String location) {
    for (int i = 0; i < rutas.length; i++) {
      if (location == rutas[i] || location.startsWith('${rutas[i]}/')) {
        return i;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final hasNotch = MediaQuery.of(context).viewPadding.top > 35;
    final textTheme = Theme.of(context).textTheme;
    final userInfoAsync = ref.watch(userInfoProvider);
    final location = GoRouter.of(
      context,
    ).routerDelegate.currentConfiguration.uri.toString();
    final navDrawerIndex = _getIndexFromRoute(location);

    return NavigationDrawer(
      indicatorColor: const Color.fromARGB(255, 188, 201, 241),
      elevation: 1,
      selectedIndex: navDrawerIndex,
      onDestinationSelected: (value) {
        final selectedRoute = rutas[value];
        context.go(selectedRoute);
        widget.scaffoldKey.currentState?.closeDrawer();
      },
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20, hasNotch ? 0 : 20, 16, 0),
          child: Text('Saludos', style: textTheme.titleMedium),
        ),

        userInfoAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(),
          ),
          error: (err, stack) => const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Error al cargar'),
          ),
          data: (userInfo) {
            if (userInfo.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No hay información'),
              );
            }
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 16, 0),
              child: Text(
                '${userInfo['grade']} ${userInfo['name']}',
                style: textTheme.titleSmall,
              ),
            );
          },
        ),

        const Padding(
          padding: EdgeInsets.fromLTRB(28, 10, 28, 10),
          child: Divider(),
        ),

        userInfoAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(),
          ),
          error: (err, stack) => const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Error al cargar'),
          ),
          data: (userInfo) {
            if (userInfo.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No hay información'),
              );
            }
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 16, 10),
              child: Text(
                '${userInfo['department']}',
                style: textTheme.titleSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        ),

        const NavigationDrawerDestination(
          icon: Icon(Icons.list_alt_outlined),
          label: Text('Partes'),
        ),
        const SizedBox(height: 10),
        const NavigationDrawerDestination(
          icon: Icon(Icons.password),
          label: Text('Cambiar contraseña'),
        ),

        const Padding(
          padding: EdgeInsets.fromLTRB(28, 5, 28, 5),
          child: Divider(),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(28, 5, 16, 5),
          child: Text('Más opciones'),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(28, 5, 28, 5),
          child: Divider(),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.grid_3x3),
          label: Text('Datos del pdf'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: _BiometricsToggleTile(
            onBeforeAuth: () async {
              widget.scaffoldKey.currentState?.closeDrawer();
              await Future.delayed(const Duration(milliseconds: 150));
            },
          ),
        ),

        const Padding(padding: EdgeInsets.fromLTRB(28, 16, 28, 10)),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: CustomFilledButton(
            onPressed: () {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => logoutDialog(),
              );
            },
            text: 'Cerrar sesión',
          ),
        ),
      ],
    );
  }

  Widget logoutDialog() {
    return AlertDialog(
      title: const Text('¿Deseas cerrar sesión?'),
      content: const Text('Esta acción te desconectará de la aplicación.'),
      actions: [
        TextButton(
          child: const Text('Cancelar'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        CustomFilledButton(
          text: 'Cerrar sesión',
          onPressed: () {
            Navigator.of(context).pop();
            ref.read(authProvider.notifier).logout();
          },
        ),
      ],
    );
  }
}

class _BiometricsToggleTile extends ConsumerStatefulWidget {
  const _BiometricsToggleTile({this.onBeforeAuth});
  final Future<void> Function()? onBeforeAuth;

  @override
  ConsumerState<_BiometricsToggleTile> createState() => _BiometricsToggleTileState();
}

class _BiometricsToggleTileState extends ConsumerState<_BiometricsToggleTile> {
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    final supportAsync = ref.watch(lockSupportFutureProvider);
    final enabledAsync = ref.watch(biometricsEnabledFutureProvider);
    final localAuth = ref.read(localAuthServiceProvider);
    final textTheme = Theme.of(context).textTheme;

    return supportAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (supported) {
        if (!supported) return const SizedBox.shrink();

        return enabledAsync.when(
          loading: () => const ListTile(
            leading: Icon(Icons.fingerprint),
            title: Text('Autenticación biométrica'),
            trailing: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (_, __) => const SizedBox.shrink(),
          data: (enabled) => SwitchListTile(
            secondary: const Icon(Icons.fingerprint),
            title: Text('Habilitar autenticación biométrica', style: textTheme.bodyMedium),
            value: enabled,
            onChanged: busy
                ? null
                : (v) async {
                    setState(() => busy = true);
                    if (widget.onBeforeAuth != null) {
                      await widget.onBeforeAuth!();
                    } else {
                      Scaffold.maybeOf(context)?.closeDrawer();
                      await Future.delayed(const Duration(milliseconds: 150));
                    }

                    if (v) {
                      final plugin = LocalAuthentication();

                      try {
                        final ok = await plugin.authenticate(
                          localizedReason: 'Confirma tu identidad para activar el bloqueo',
                          options: const AuthenticationOptions(
                            stickyAuth: true,
                            biometricOnly: false,
                            useErrorDialogs: true,
                          ),
                        );

                        if (!ok) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(const SnackBar(
                                content: Text('No se pudo activar: autenticación cancelada o fallida'),
                              ));
                          }
                          setState(() => busy = false);
                          return;
                        }
                      } on PlatformException catch (e) {
                        final msg = switch (e.code) {
                          'NotEnrolled'    => 'No hay huella/FaceID registrada. Configúrala en Ajustes.',
                          'PasscodeNotSet' => 'No hay bloqueo de pantalla. Configura PIN/Patrón/Passcode.',
                          'NotAvailable'   => 'La autenticación local no está disponible en este dispositivo.',
                          _                => 'No se puede usar autenticación local. (${e.code})',
                        };
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(content: Text(msg)));
                        }
                        setState(() => busy = false);
                        return;
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(const SnackBar(content: Text('Error inesperado en autenticación')));
                        }
                        setState(() => busy = false);
                        return;
                      }
                    }

                    await localAuth.setBiometricsEnabled(v);
                    if (v) ref.read(lockRequiredProvider.notifier).state = true;

                    ref.refresh(biometricsEnabledFutureProvider);

                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(
                          content: Text(v ? 'Bloqueo biométrico habilitado' : 'Bloqueo biométrico deshabilitado'),
                        ));
                    }
                    setState(() => busy = false);
                  },
          ),
        );
      },
    );
  }
}
