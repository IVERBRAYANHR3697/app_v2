import 'package:ciber_parte_full/core/network/dio_client.dart';
import 'package:ciber_parte_full/features/detection/repository/detection_repository.dart';
import 'package:ciber_parte_full/features/detection/service/qr_service.dart';
import 'package:ciber_parte_full/features/detection/view_model/detection_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final detectionViewModelProvider = StateNotifierProvider<DetectionViewModel, DetectionState>((ref) {
  final dio = ref.watch(dioProvider);
  return DetectionViewModel(
    QRService(),
    DetectionRepository(dio),
  );
});
