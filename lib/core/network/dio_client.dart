import 'package:ciber_parte_full/config/constants/environment.dart';
import 'package:ciber_parte_full/core/storage/shared_prefs_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(baseUrl: Environment.apiUrl, contentType: 'application/json'),
  );

  final sharedPrefsService = SharedPrefsService();

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await sharedPrefsService.getToken();
        options.headers['Accept'] = 'application/json';
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (e, handler) {
        debugPrint('Dio error: ${e.message}');
        return handler.next(e);
      },
    ),
  );

  return dio;
});
