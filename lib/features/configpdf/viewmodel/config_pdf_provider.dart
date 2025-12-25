import 'package:ciber_parte_full/features/configpdf/model/config_pdf_model.dart';
import 'package:ciber_parte_full/features/configpdf/model/staff_model.dart';
import 'package:ciber_parte_full/features/configpdf/repository/config_pdf_repository.dart';
import 'package:ciber_parte_full/features/configpdf/viewmodel/config_pdf_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final staffElegiblesProvider = FutureProvider.family<List<StaffPdf>, int>((ref, departamentoId) async {
  final repository = ref.watch(configRepositoryProvider);
  return repository.getStaffElegibles(departamentoId);
});



class ConfigState {
  final ConfigPdf? config;
  final bool isLoading;
  final String? error;

  const ConfigState({
    this.config,
    this.isLoading = false,
    this.error,
  });

  ConfigState copyWith({
    ConfigPdf? config,
    bool? isLoading,
    String? error,
  }) {
    return ConfigState(
      config: config ?? this.config,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ConfigNotifier extends StateNotifier<ConfigState> {
  final ConfigRepository repository;

  ConfigNotifier(this.repository) : super(const ConfigState());

  Future<void> fetchConfig(int departamentoId, {bool force = false}) async {
    if (!force && state.config != null && state.config!.departamentoId == departamentoId) return;

    try {
      state = state.copyWith(isLoading: true, error: null);
      final cfg = await repository.getConfig(departamentoId);
      state = state.copyWith(config: cfg, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> updateConfig({
    required int departamentoId,
    String? tituloGeneral,
    String? tituloTabla1,
    String? tituloTabla2,
    String? tituloTabla3,
    String? codigo,
    String? staffGeneral,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final current = state.config ??
          ConfigPdf(
            departamentoId: departamentoId,
            exists: false,
            tituloGeneral: '',
            tituloTabla1: '',
            tituloTabla2: '',
            tituloTabla3: '',
            codigo: '',
            staffGeneral: '',
          );

      final toSave = current.copyWith(
        departamentoId: departamentoId,
        tituloGeneral: tituloGeneral ?? current.tituloGeneral,
        tituloTabla1: tituloTabla1 ?? current.tituloTabla1,
        tituloTabla2: tituloTabla2 ?? current.tituloTabla2,
        tituloTabla3: tituloTabla3 ?? current.tituloTabla3,
        codigo: codigo ?? current.codigo,
        staffGeneral: staffGeneral ?? current.staffGeneral,
      );

      final updated = await repository.upsertConfig(toSave);
      state = state.copyWith(config: updated, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }
}

final configProvider = StateNotifierProvider<ConfigNotifier, ConfigState>((ref) {
  final repository = ref.watch(configRepositoryProvider);
  return ConfigNotifier(repository);
});
