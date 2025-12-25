
import 'dart:io';
import 'package:ciber_parte_full/features/detection/service/qr_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/detection_repository.dart';
import 'package:image/image.dart' as img;
import '../model/predict_result.dart';

enum DetectionStatus { initial, loading, success, error }

enum DetectionStep { scanningSignature, scanningQR, uploadingImage, none }

class DetectionState {
  final File? image;
  final DetectionStatus status;
  final String? message;
  final PredictResult? result;
  final DetectionStep currentStep;

  DetectionState({
    this.image,
    this.status = DetectionStatus.initial,
    this.message,
    this.result,
    this.currentStep = DetectionStep.none,
  });

  DetectionState copyWith({
    File? image,
    bool setImageExplicitly = false,
    DetectionStatus? status,
    String? message,
    PredictResult? result,
    DetectionStep? currentStep,
  }) {
    return DetectionState(
      image: setImageExplicitly ? image : (image ?? this.image),
      status: status ?? this.status,
      message: message ?? this.message,
      result: result ?? this.result,
      currentStep: currentStep ?? this.currentStep,
    );
  }
}

class DetectionViewModel extends StateNotifier<DetectionState> {
  DetectionViewModel(
    this._qrService,
    this._repository, {
    this.onSuccess,
    this.demoSignature = true,
  }) : super(DetectionState());

  final DetectionRepository _repository;
  final QRService _qrService;
  final void Function(String message)? onSuccess;
  final bool demoSignature;


  Future<File> compressImage(
    File file, {
    int maxSizeKB = 1200, 
  }) async {
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception('No se pudo decodificar la imagen!');

    int quality = 80;
    img.Image current = decoded;
    List<int> jpeg = img.encodeJpg(current, quality: quality);

    while (jpeg.length / 1024 > maxSizeKB && quality > 30) {
      quality -= 10;
      jpeg = img.encodeJpg(current, quality: quality);
    }
    while (jpeg.length / 1024 > maxSizeKB &&
        current.width > 600 &&
        current.height > 600) {
      final newWidth = (current.width * 0.8).toInt();
      final newHeight = (current.height * 0.8).toInt();
      current = img.copyResize(current, width: newWidth, height: newHeight);
      jpeg = img.encodeJpg(current, quality: quality);
    }

    final outPath =
        '${file.parent.path}/compressed_${file.uri.pathSegments.last}';
    final outFile = File(outPath);
    await outFile.writeAsBytes(jpeg);

    final sizeKB = outFile.lengthSync() / 1024;
    print(
      '📦 Imagen final: ${sizeKB.toStringAsFixed(1)} KB '
      '(${current.width}x${current.height}, quality $quality)',
    );

    return outFile;
  }

  Future<File> cropBottomArea(File file, {double bottomFraction = 0.35}) async {
    final bytes = await file.readAsBytes();
    final imageDecoded = img.decodeImage(bytes);
    if (imageDecoded == null)
      throw Exception('No se pudo decodificar la imagen!');

    final h = imageDecoded.height;
    final w = imageDecoded.width;

    final cropHeight = (h * bottomFraction).toInt();
    final cropped = img.copyCrop(
      imageDecoded,
      x: 0,
      y: h - cropHeight,
      width: w,
      height: cropHeight,
    );

    final tempPath =
        '${file.parent.path}/cropped_${file.uri.pathSegments.last}';
    return File(tempPath).writeAsBytes(img.encodeJpg(cropped, quality: 95));
  }

  /* Future<void> procesarImagen(File image) async {
    // MÉTODO ORIGINAL (no borrar)
    ...
  } */

  Future<void> procesarImagen(File image) async {
  state = state.copyWith(
    status: DetectionStatus.loading,
    image: image,
    currentStep: DetectionStep.scanningSignature,
  );

  await Future.delayed(const Duration(milliseconds: 800));

  try {
    final fullCompressed = await compressImage(image, maxSizeKB: 1200);

    final croppedForSignature = await cropBottomArea(
      fullCompressed,
      bottomFraction: 0.35,
    );

    final result = demoSignature
        ? PredictResult(
            label: 'real',
            pReal: 0.87,
            pForge: 0.13,
            thresholdUsed: 0.5,
            tta: 0,
            latencyMs: 0,
            error: null,
          )
        : await _repository.uploadSignature(croppedForSignature);

    if (!result.isValid) {  
      state = state.copyWith(
        status: DetectionStatus.success,
        result: result,
        image: null,
        setImageExplicitly: true,
        message: 'Documento inválido',
        currentStep: DetectionStep.none,
      );
      return;
    }
    state = state.copyWith(currentStep: DetectionStep.scanningQR);
    await Future.delayed(const Duration(milliseconds: 800));

    final qrId = await _qrService.scanQRCode(fullCompressed);
    if (qrId == null || qrId.isEmpty) {
      state = state.copyWith(
        status: DetectionStatus.success,
        result: result,
        image: null,
        setImageExplicitly: true,
        //message: 'Firma válida, pero no se detectó QR.',
        message: 'Falló al analizar.',
        currentStep: DetectionStep.none,
      );
      return;
    }

    state = state.copyWith(currentStep: DetectionStep.uploadingImage);
    await Future.delayed(const Duration(milliseconds: 800));

    await _repository.enviarParteConImagen(
      imageFile: fullCompressed,
      parteId: qrId,
      pReal: result.pReal,
      pForge: result.pForge,
    );

    state = state.copyWith(
      status: DetectionStatus.success,
      result: result,
      image: null,
      setImageExplicitly: true,
      message: 'Imagen enviada correctamente',
      currentStep: DetectionStep.none,
    );
  } catch (e) {
    state = state.copyWith(
      status: DetectionStatus.error,
      image: null,
      setImageExplicitly: true,
      message: 'Error: ${e.toString()}',
      currentStep: DetectionStep.none,
    );
  }
}
  void reset() {
    state = DetectionState();
  }
}
