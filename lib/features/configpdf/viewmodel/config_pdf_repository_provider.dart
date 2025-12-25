import 'package:ciber_parte_full/features/configpdf/repository/config_pdf_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ciber_parte_full/core/network/dio_client.dart';


final configRepositoryProvider = Provider<ConfigRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ConfigRepository(dio);
});
