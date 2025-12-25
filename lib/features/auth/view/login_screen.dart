import 'package:ciber_parte_full/config/theme/colors.dart';
import 'package:ciber_parte_full/features/auth/view_model/auth_provider.dart';
import 'package:ciber_parte_full/features/auth/view_model/login_form_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  void showSnackBar(
    BuildContext context,
    String message, {
    bool error = false,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loginForm = ref.watch(loginFormProvider);
    final obscureText = ref.watch(obscureTextProvider);

    final textTheme = Theme.of(context).textTheme;

    ref.listen(authProvider, (previous, next) {
      if (next.authStatus == AuthStatus.notAuthenticated &&
          next.errorMessage != null &&
          next.errorMessage!.isNotEmpty) {

        showSnackBar(context, next.errorMessage!, error: true);
      }

      if (next.authStatus == AuthStatus.authenticated &&
          previous?.authStatus != AuthStatus.authenticated) {

        showSnackBar(context, 'Inicio de sesión exitoso', error: false);
      }
    });

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 235, 238, 252),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Column(
              children: [
                Image.asset('assets/logo.gif', width: 170, height: 170),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'SIS DEL PARTE DEL PERSONAL',
                        textAlign:
                            TextAlign.center, // 👈 centrado dentro del Flexible
                        style: textTheme.titleMedium!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Usuario',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  onChanged: ref.read(loginFormProvider.notifier).onEmailChange,
                  decoration: InputDecoration(
                    hintText: 'Ingrese su usuario',
                    prefixIcon: const Icon(Icons.person_outline),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    errorText: loginForm.isFormPosted
                        ? loginForm.email.errorMessage
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Contraseña',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  onChanged: ref
                      .read(loginFormProvider.notifier)
                      .onPasswordChange,
                  decoration: InputDecoration(
                    hintText: 'Ingrese su contraseña',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscureText ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        ref.read(obscureTextProvider.notifier).state =
                            !obscureText;
                      },
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    errorText: loginForm.isFormPosted
                        ? loginForm.password.errorMessage
                        : null,
                  ),
                  onFieldSubmitted: (_) =>
                      ref.read(loginFormProvider.notifier).onFormSubmit,
                  obscureText: obscureText,
                ),

                const SizedBox(height: 50),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: loginForm.isPosting
                        ? null
                        : () => ref
                              .read(loginFormProvider.notifier)
                              .onFormSubmit(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.azulAviacionOscuro,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: loginForm.isPosting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            'Iniciar sesion',
                            style: textTheme.titleSmall!.copyWith(
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
