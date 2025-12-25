import 'package:ciber_parte_full/core/storage/shared_prefs_service.dart';
import 'package:ciber_parte_full/features/partes/model/oficial_model.dart';
import 'package:ciber_parte_full/features/partes/model/parte_model.dart';
import 'package:ciber_parte_full/features/partes/model/parte_resumen_model.dart';
import 'package:dio/dio.dart';

class ParteRepository {
  final Dio _dio;

  ParteRepository(this._dio);

  Future<List<Oficial>> getOficiales(int departamentoId) async {

    try {
      final response = await _dio.get(
        '/departamentos/$departamentoId/staff',
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      final List<dynamic> data = response.data['data'];
      return data
          .map((json) => Oficial.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      print('DioError: ${e.response?.statusCode} ${e.response?.data}');
      throw Exception('Error al cargar oficiales');
    } catch (e) {
      print('Error desconocido: $e');
      throw Exception('Error inesperado al obtener oficiales');
    }
  }

  Future<void> guardarParte(Map<String, dynamic> data) async {
    try {
      final prefs = SharedPrefsService();
      final userInfo = await prefs.getUserInfo();
      final idStaff = userInfo['id_staff'];
      data['staff_id'] = idStaff;
      final response = await _dio.post(
        '/partes',
        data: data,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      print('Parte guardado correctamente: ${response.data}');
    } on DioException catch (e) {
      print(
        'DioError al guardar parte: ${e.response?.statusCode} ${e.response?.data}',
      );
      throw Exception('Error al guardar parte');
    } catch (e) {
      print('Error inesperado al guardar parte: $e');
      throw Exception('Error inesperado al guardar parte');
    }
  }

  Future<void> actualizarParte(int id, Map<String, dynamic> data) async {
    try {
      final prefs = SharedPrefsService();
      final userInfo = await prefs.getUserInfo();
      data['staff_id'] = userInfo['id_staff'];
      await _dio.put(
        '/partes/$id',
        data: data,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      print('Parte $id actualizado correctamente');
    } on DioException catch (e) {
      print('DioError al actualizar parte: ${e.response?.data}');
      throw Exception('Error al actualizar parte');
    } catch (e) {
      throw Exception('Error inesperado al actualizar parte');
    }
  }

  Future<List<Parte>> getPartesPorFecha(
    DateTime fecha,
    int departamentoId,
  ) async {
    
    try {
      final String fechaFormateada = fecha.toIso8601String().split('T')[0];

      final response = await _dio.get(
        '/partes',
        queryParameters: {
          'fecha': fechaFormateada,
          'departamentoId': departamentoId,
        },
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      final List<dynamic> data = response.data['partes'];

      return data
          .map((json) => Parte.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      print('DioError: ${e.response?.statusCode} ${e.response?.data}');
      throw Exception('Error al cargar partes');
    } catch (e) {
      print('Error desconocidosssss: $e');
      throw Exception('Error inesperado al obtener partes');
    }
  }

  Future<ParteResumen> getResumenDeParte(int parteId) async {
    try {
      final response = await _dio.get(
        '/partes/$parteId/resumen',
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      return ParteResumen.fromJson(response.data);
    } on DioException catch (e) {
      print('DioError: ${e.response?.statusCode} ${e.response?.data}');
      throw Exception('Error al cargar resumen');
    } catch (e) {
      print('Error desconocido: $e');
      throw Exception('Error inesperado al obtener resumen');
    }
  }

  Future<void> actualizarFechas(List<Map<String, dynamic>> data) async {
    try {
      await _dio.put(
        '/parte-detalles/actualizar-fechas-masivo',
        data: data,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
    } on DioException catch (e) {
      print(
        'DioError al actualizar fechas: ${e.response?.statusCode} ${e.response?.data}',
      );
      throw Exception('Error al actualizar fechas');
    } catch (e) {
      print('Error desconocido al actualizar fechas: $e');
      throw Exception('Error inesperado al actualizar fechas');
    }
  }

  Future<void> actualizarApproved(int id, bool approved) async {
    try {
      await _dio.put(
        '/partes/$id/approved',
        data: {'approved': approved},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
    } on DioException catch (e) {
      print(
        'DioError al actualizar approved: '
        '${e.response?.statusCode} ${e.response?.data}',
      );
      throw Exception('Error al actualizar approved');
    } catch (e) {
      print('Error desconocido al actualizar approved: $e');
      throw Exception('Error inesperado al actualizar approved');
    }
  }
}
