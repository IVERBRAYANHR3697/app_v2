import 'package:ciber_parte_full/features/auth/model/auth_model.dart';
import 'package:ciber_parte_full/features/auth/model/change_passworrd_model.dart';
import 'package:dio/dio.dart';

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  Future<LoginResponse> login(String username, String password) async {
    try {
      final response = await _dio.post(
        '/login',
        data: {'email': username, 'password': password},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      return LoginResponse.fromJson(response.data);
    } on DioException catch (e) {
      print('❌ DioError: ${e.response?.statusCode} ${e.response?.data}');
      if (e.response?.statusCode == 401) {
        throw Exception('Credenciales incorrectas');
      }
      if (e.response?.statusCode == 429) {
        throw Exception('Demasiados intentos. Inténtalo más tarde.');
      }
      throw Exception('Error de autenticación');
    } catch (e) {
      print('Error desconocido: $e');
      throw Exception('Error al realizar login');
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post(
        '/logout',
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
    } on DioException catch (e) {
      print(
        '❌ DioError en logout: ${e.response?.statusCode} ${e.response?.data}',
      );
      throw Exception('Error al cerrar sesión');
    } catch (e) {
      print('Error desconocido en logout: $e');
      throw Exception('Error desconocido al cerrar sesión');
    }
  }

  Future<ChangePasswordResponse> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final response = await _dio.post(
        '/change-password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
          'new_password_confirmation': confirmPassword,
        },
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      return ChangePasswordResponse.fromJson(response.data);
    } on DioException catch (e) {
      print(
        '❌ DioError ChangePassword: ${e.response?.statusCode} ${e.response?.data}',
      );
      throw Exception(
        e.response?.data['message'] ?? 'Error al cambiar contraseña',
      );
    } catch (e) {
      print('Error desconocido ChangePassword: $e');
      throw Exception('Error al cambiar contraseña');
    }
  }
}
