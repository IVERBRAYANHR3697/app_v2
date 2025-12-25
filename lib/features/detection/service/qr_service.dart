import 'dart:io';
import 'package:flutter_exif_rotation/flutter_exif_rotation.dart';
import 'package:image/image.dart' as img;
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';

class QRService {
  Future<File> _resizeImage(File file, {int maxDimension = 1024}) async {
    final bytes = await file.readAsBytes();
    img.Image? image = img.decodeImage(bytes);
    if (image == null) throw Exception('No se pudo decodificar la imagen');

    int width = image.width;
    int height = image.height;

    if (width > maxDimension || height > maxDimension) {
      if (width > height) {
        height = (height * maxDimension / width).round();
        width = maxDimension;
      } else {
        width = (width * maxDimension / height).round();
        height = maxDimension;
      }
      image = img.copyResize(image, width: width, height: height);
    }

    final resizedBytes = img.encodeJpg(image);
    final tempPath = file.parent.path;
    return await File('$tempPath/resized_${file.uri.pathSegments.last}')
        .writeAsBytes(resizedBytes);
  }

  Future<String?> scanQRCode(File imageFile) async {
    try {
      print('📸 Corrigiendo rotación...');
      File rotatedImage = await FlutterExifRotation.rotateImage(
        path: imageFile.path,
      );


      File resizedImage = await _resizeImage(rotatedImage, maxDimension: 1024);


      final inputImage = InputImage.fromFile(resizedImage);
      final barcodeScanner = BarcodeScanner(formats: [BarcodeFormat.qrCode]);

      final barcodes = await barcodeScanner.processImage(inputImage);
      await barcodeScanner.close();

      if (barcodes.isEmpty) {
        print('No se detectó QR');
        return null;
      }

      final rawValue = barcodes.first.rawValue;
      if (rawValue == null || rawValue.isEmpty) {
        print('QR vacío');
        return null;
      }

      print('QR detectado: $rawValue');
      return rawValue;
    } catch (e) {
      print('Error procesando QR: $e');
      return null;
    }
  }
}

