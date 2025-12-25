import 'package:ciber_parte_full/config/constants/environment.dart';
import 'package:ciber_parte_full/config/router/app_router.dart';
import 'package:ciber_parte_full/config/theme/app_theme.dart';
import 'package:ciber_parte_full/core/app_restart/app_root.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Environment.initEnvironment();
  runApp(const AppRoot());
}
class MyApp extends ConsumerWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context, ref) {
    final appRouter = ref.watch(goRouterProvider);

    return MaterialApp.router(
      routerConfig: appRouter,
      theme:AppTheme().getTheme(),
      locale: Locale('es', 'ES'),
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: [Locale('es', 'ES')],
      debugShowCheckedModeBanner: false,
    );
  }
}

