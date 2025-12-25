import 'package:ciber_parte_full/core/network/dio_client.dart';
import 'package:ciber_parte_full/features/partes/repository/parte_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final oficialRepositoryProvider = Provider<ParteRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ParteRepository(dio);
});
