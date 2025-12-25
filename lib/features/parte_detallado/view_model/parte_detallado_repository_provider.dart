import 'package:ciber_parte_full/features/parte_detallado/repository/parte_detallado_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ciber_parte_full/core/network/dio_client.dart';

final parteDetalladoRepositoryProvider =
    Provider<ParteDetalladoRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ParteDetalladoRepository(dio);
});
