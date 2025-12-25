import 'package:ciber_parte_full/features/parte_detallado/model/parte_detallado_model.dart';
import 'package:dio/dio.dart';

class ParteDetalladoRepository {
  final Dio _dio;

  ParteDetalladoRepository(this._dio);

  Future<ParteDetallado> fetchParteDetallado(int id) async {
    try {
      final response = await _dio.get(
        '/partedetallado/$id',
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      return ParteDetallado.fromJson(response.data);
    } on DioException catch (e) {
      print(
        'DioError al obtener parte detallado: ${e.response?.statusCode} ${e.response?.data}',
      );
      throw Exception('Error al obtener parte detallado');
    } catch (e) {
      print('Error inesperado: $e');
      throw Exception('Error inesperado al obtener parte detallado');
    }
  }

  Future<void> saveExtras(
    int parteId,
    List<Map<String, dynamic>> extras,
  ) async {
    try {
      await _dio.post(
        '/parte-detallado/$parteId/extras',
        data: extras,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
    } on DioException catch (e) {
      print(
        'DioError al guardar extras: ${e.response?.statusCode} ${e.response?.data}',
      );
      throw Exception('Error al guardar extras');
    } catch (e) {
      print('Error inesperado al guardar extras: $e');
      throw Exception('Error inesperado al guardar extras');
    }
  }
}
