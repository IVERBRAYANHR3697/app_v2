import 'package:ciber_parte_full/config/theme/colors.dart';
import 'package:ciber_parte_full/features/auth/view_model/changePasswordFormProvider.dart';
import 'package:ciber_parte_full/features/shared/widgets/side_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ChangePasswordScreen extends ConsumerWidget {
  const ChangePasswordScreen({super.key});

  void showSnack(BuildContext context, String message, {bool error = false}) {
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
    final state = ref.watch(changePasswordProvider);

    final scaffoldKey = GlobalKey<ScaffoldState>();

    ref.listen(changePasswordProvider, (previous, next) {
      if (next.errorMessage != null) {
        showSnack(context, next.errorMessage!, error: true);
      }
      if (next.successMessage != null) {
        showSnack(context, next.successMessage!);
        context.go('/');
      }
    });

    return Scaffold(
      drawer: SideMenu(scaffoldKey: scaffoldKey),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: AppColors.azulAviacionOscuro,
        title: const Text(
          'Cambiar contraseña',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _PasswordField(
              hintText: 'Contraseña actual',
              prefixIcon: Icons.lock_open,
              obscureText: true,

              onChanged: ref
                  .read(changePasswordProvider.notifier)
                  .onCurrentPasswordChanged,
            ),
            const SizedBox(height: 16),
            _PasswordField(
              hintText: 'Nueva contraseña',
              prefixIcon: Icons.lock_outline,
              obscureText: true,
              onChanged: ref
                  .read(changePasswordProvider.notifier)
                  .onNewPasswordChanged,
            ),
            const SizedBox(height: 16),
            _PasswordField(
              hintText: 'Confirmar nueva contraseña',
              prefixIcon: Icons.lock_outline,
              obscureText: true,

              onChanged: ref
                  .read(changePasswordProvider.notifier)
                  .onConfirmPasswordChanged,
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: state.isPosting
                    ? null
                    : () => ref.read(changePasswordProvider.notifier).submit(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.azulAviacionOscuro,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: state.isPosting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Cambiar contraseña',
                        style: TextStyle(color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordField extends StatefulWidget {
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final String? errorText;
  final ValueChanged<String> onChanged;

  const _PasswordField({
    required this.hintText,
    required this.prefixIcon,
    required this.onChanged,
    this.obscureText = false,
    this.errorText,
    super.key,
  });

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  late bool _obscure;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      obscureText: _obscure,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: Icon(widget.prefixIcon),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.grey.shade300,
            width: 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.grey.shade500,
            width: 1.4,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1.3),
        ),
        errorText: widget.errorText,
        suffixIcon: IconButton(
          icon: Icon(
            _obscure ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey[700],
          ),
          onPressed: () {
            setState(() {
              _obscure = !_obscure;
            });
          },
        ),
      ),
    );
  }
}
