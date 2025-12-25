import 'package:ciber_parte_full/core/network/dio_client.dart';
import 'package:ciber_parte_full/features/estados/repository/estados_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final estadoRepositoryProvider = Provider<EstadoRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return EstadoRepository(dio);
});