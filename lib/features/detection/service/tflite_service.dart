import 'dart:io';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import '../model/detection_result.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class TFLiteService {
  late Interpreter _interpreter;
  late Map<String, String> routesEs;
  late Map<int, String> invMap;
  late double tauGlobal;

  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset('assets/modelocolab.tflite');

    final String metaJson = await rootBundle.loadString('assets/meta.json');
    final Map<String, dynamic> meta = json.decode(metaJson);

    routesEs = Map<String, String>.from(meta['routes_es'] ?? {});


    final Map<String, dynamic> rawInvMap = meta['inv_map'] ?? {};
    invMap = {
      for (var e in rawInvMap.entries) int.parse(e.key): e.value.toString(),
    };


    tauGlobal = meta['tau_global']?.toDouble() ?? 0.25;

    print("Modelo cargado ✅");
    print("routesEs: $routesEs, tauGlobal=$tauGlobal");
    print("invMap: $invMap");
  }

  Future<DetectionResult> runModel(File imageFile) async {
  final imageBytes = await imageFile.readAsBytes();
  final image = img.decodeImage(imageBytes)!;
  final resized = img.copyResize(image, width: 224, height: 224);

  final inputTensor = List.generate(
    1,
    (_) => List.generate(
      224,
      (y) => List.generate(224, (x) {
        final pixel = resized.getPixel(x, y);
        return [pixel.r / 255.0, pixel.g / 255.0, pixel.b / 255.0];
      }),
    ),
  );

  final output = List.generate(1, (_) => List.filled(invMap.length, 0.0));
  _interpreter.run(inputTensor, output);

  final probabilities = output[0];
  print("Probabilidades: $probabilities");

  final maxProb = probabilities.reduce((a, b) => a > b ? a : b);
  final maxIndex = probabilities.indexOf(maxProb);

  final rawLabel = invMap[maxIndex] ?? "UNKNOWN";
  final appLabel = routesEs[rawLabel] ?? "UNKNOWN";

  if (maxProb >= tauGlobal) {
    print("Detectado: $rawLabel → $appLabel, Prob: $maxProb");
    return DetectionResult(
      labelIndex: maxIndex,
      rawLabel: rawLabel,
      appLabel: appLabel,
      probability: maxProb,
    );
  } else {
    print("UNKNOWN (baja confianza)");
    return DetectionResult(
      labelIndex: -1,
      rawLabel: "UNKNOWN",
      appLabel: "UNKNOWN",
      probability: maxProb,
    );
  }
}

}
