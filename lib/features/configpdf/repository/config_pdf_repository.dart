import 'package:ciber_parte_full/features/configpdf/model/config_pdf_model.dart';
import 'package:ciber_parte_full/features/configpdf/model/staff_model.dart';
import 'package:dio/dio.dart';

class ConfigRepository {
  final Dio _dio;
  ConfigRepository(this._dio);

  Future<ConfigPdf> getConfig(int departamentoId) async {
    try {
      final response = await _dio.get(
        '/config-departamentos',
        queryParameters: {'departamento_id': departamentoId},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      return ConfigPdf.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      print(
        'DioError getConfig: ${e.response?.statusCode} ${e.response?.data}',
      );
      throw Exception('Error al obtener configuración');
    } catch (e) {
      print('Error inesperado getConfig: $e');
      throw Exception('Error inesperado al obtener configuración');
    }
  }

  Future<ConfigPdf> upsertConfig(ConfigPdf config) async {
    try {
      final response = await _dio.put(
        '/config-departamentos',
        data: config.toBody(),
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      final resp = response.data as Map<String, dynamic>;
      final normalized = <String, dynamic>{
        'departamento_id': resp['departamento_id'],
        'exists': true,
        'data': resp['data'] ?? {},
      };

      return ConfigPdf.fromJson(normalized);
    } on DioException catch (e) {
      print(
        'DioError upsertConfig: ${e.response?.statusCode} ${e.response?.data}',
      );
      throw Exception('Error al guardar configuración');
    } catch (e) {
      print('Error inesperado upsertConfig: $e');
      throw Exception('Error inesperado al guardar configuración');
    }
  }

  Future<List<StaffPdf>> getStaffElegibles(int departamentoId) async {
    try {
      final response = await _dio.get(
        '/staff-elegibles',
        queryParameters: {'departamento_id': departamentoId},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      final data = response.data as List<dynamic>;
      return data.map((e) => StaffPdf.fromJson(e)).toList();
    } on DioException catch (e) {
      print(
        'DioError getStaffElegibles: ${e.response?.statusCode} ${e.response?.data}',
      );
      throw Exception('Error al obtener staff elegibles');
    } catch (e) {
      print('Error inesperado getStaffElegibles: $e');
      throw Exception('Error inesperado al obtener staff elegibles');
    }
  }
}
