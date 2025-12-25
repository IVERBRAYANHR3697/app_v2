import 'dart:convert';
import 'dart:io';
import 'package:ciber_parte_full/features/detection/model/predict_result.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart';

class DetectionRepository {
  final Dio _dio;

  DetectionRepository(this._dio);

  final Dio dioPython =
      Dio(
          BaseOptions(
            baseUrl: 'http://192.168.100.199:5000',
            //baseUrl: 'http://192.168.000.000:5000',
            contentType: 'multipart/form-data',
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 20),
          ),
        )
        ..interceptors.add(
          LogInterceptor(
            request: true,
            requestBody: true,
            responseBody: true,
            responseHeader: false,
            error: true,
            logPrint: (obj) => debugPrint(obj.toString()),
          ),
        );

  Future<PredictResult> uploadSignature(
    File file, {
    double threshold = 0.7,
    int tta = 0,
  }) async {
    debugPrint("📤 Llamando a uploadSignature...");
    try {
      final formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(
          file.path,
          filename: "signature.png",
          contentType: DioMediaType.parse("image/png"),
        ),
      });

      debugPrint("📝 FormData listo, enviando al backend Python...");

      final response = await dioPython.post(
        '/predict',
        data: formData,
        queryParameters: {"threshold": threshold, "tta": tta},
      );

      debugPrint("✅ Respuesta recibida: ${response.data}");
      return PredictResult.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        debugPrint('Status Code: ${e.response?.statusCode}');
        debugPrint('Response Data: ${e.response?.data}');
      } else {
        debugPrint('No response received');
      }

      throw Exception(
        'DioException: type=${e.type}, message=${e.message}, uri=${e.requestOptions.uri}, '
        'status=${e.response?.statusCode}, data=${e.response?.data}',
      );
    } catch (e, s) {

      debugPrint('Error: $e');

      throw Exception('Unexpected error: $e');
    }
  }

  Future<void> enviarParteConImagen({
    required File imageFile,
    required String parteId,
    required double pReal,
    required double pForge,
  }) async {
    try {
      final fileName = basename(imageFile.path);
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
        'p_real': pReal.toString(),
        'p_forge': pForge.toString(),
      });

      final Map<String, dynamic> parsed = jsonDecode(parteId);
      final int id = int.parse(parsed['nro'].toString());

      final response = await _dio.post(
        '/verificar/$id',
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      print('Registro guardado: ${response.data}');
    } on DioException catch (e) {
      print(
        'DioError al enviar parte: ${e.response?.statusCode} ${e.response?.data}',
      );
      throw Exception('Error al enviar el parte');
    } catch (e) {
      print('Error inesperado al enviar parte: $e');
      throw Exception('Error inesperado al enviar el parte');
    }
  }
}
