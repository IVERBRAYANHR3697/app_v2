import 'package:ciber_parte_full/core/storage/shared_prefs_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final sharedPrefsServiceProvider = Provider((ref) => SharedPrefsService());

final userInfoProvider = FutureProvider<Map<String, String?>>((ref) async {
  final prefsService = ref.watch(sharedPrefsServiceProvider);
  final userInfo = await prefsService.getUserInfo();
  return userInfo;
});
