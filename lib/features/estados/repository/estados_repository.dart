import 'package:ciber_parte_full/features/estados/model/estado_model.dart';
import 'package:dio/dio.dart';

class EstadoRepository {
  final Dio _dio;

  EstadoRepository(this._dio);

  Future<List<Estado>> getEstados(int departamentoId) async {
    try {
      final response = await _dio.get(
        '/estados',
        queryParameters: {'departamento_id': departamentoId},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      final List<dynamic> data = response.data['data'];

      return data
          .map((json) => Estado.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      print(
        'DioError al cargar estados: ${e.response?.statusCode} ${e.response?.data}',
      );
      throw Exception('Error al cargar estados');
    } catch (e) {
      print('Error inesperado al cargar estados: $e');
      throw Exception('Error inesperado al obtener estados');
    }
  }

  Future<Estado> createEstado({
    required int? departamentoId,
    required String nombre,
    required String grupoTabla,
  }) async {
    try {
      final response = await _dio.post(
        '/estados',
        data: {
          'departamento_id': departamentoId,
          'nombre': nombre,
          'grupo_tabla': grupoTabla,
        },
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      final Map<String, dynamic> data = response.data['data'];
      return Estado.fromJson(data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final data = e.response?.data;
        final msg =
            (data?['errors']?['nombre'] as List?)?.first ??
            data?['message'] ??
            'Error de validación.';
        throw msg;
      }
      throw Exception('Error al crear estado');
    } catch (e) {
      print('Error inesperado al crear estado: $e');
      throw Exception('Error inesperado al crear estado');
    }
  }

  Future<Estado> updateEstado({
    required int id,
    int? departamentoId,
    String? nombre,
    String? grupoTabla,
  }) async {
    try {
      final response = await _dio.put(
        '/estados/$id',
        data: {
          if (departamentoId != null) 'departamento_id': departamentoId,
          if (nombre != null) 'nombre': nombre,
          if (grupoTabla != null) 'grupo_tabla': grupoTabla,
        },
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      final Map<String, dynamic> data = response.data['data'];
      return Estado.fromJson(data);
    } on DioException catch (e) {
      print(
        '❌ DioError al actualizar estado: ${e.response?.statusCode} ${e.response?.data}',
      );
      throw Exception('Error al actualizar estado');
    } catch (e) {
      print('Error inesperado al actualizar estado: $e');
      throw Exception('Error inesperado al actualizar estado');
    }
  }
}
