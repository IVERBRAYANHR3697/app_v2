import 'package:ciber_parte_full/features/partes/model/parte_resumen_model.dart';
import 'package:ciber_parte_full/features/partes/repository/parte_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'parte_repository_provider.dart';

class ParteResumenState {
  final ParteResumen? resumen;
  final bool isUpdating;
  final bool isLoading;
  final String? error;

  ParteResumenState({
    this.resumen,
    this.isUpdating = false,
    this.isLoading = false,
    this.error,
  });

  ParteResumenState copyWith({
    ParteResumen? resumen,
    bool? isUpdating,
    bool? isLoading,
    String? error,
  }) {
    return ParteResumenState(
      resumen: resumen ?? this.resumen,
      isLoading: isLoading ?? this.isLoading,
      isUpdating: isUpdating ?? this.isUpdating,
      error: error,
    );
  }
}

class ParteResumenNotifier extends StateNotifier<ParteResumenState> {
  final ParteRepository repository;

  ParteResumenNotifier(this.repository)
    : super(ParteResumenState(isLoading: false));

 
  Future<void> fetchResumen(
    int parteId, {
    bool force = false,
    bool silent = false,
  }) async {
    if (!force && state.resumen?.parte.id == parteId) return;

    state = state.copyWith(
      isLoading: silent ? state.isLoading : true,
      error: null,
    );

    try {
      final resumen = await repository.getResumenDeParte(parteId);
      state = state.copyWith(resumen: resumen, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> actualizarFechas(List<Map<String, dynamic>> fechas) async {
    state = state.copyWith(isUpdating: true);
    try {
      await repository.actualizarFechas(fechas);
      state = state.copyWith(isUpdating: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isUpdating: false);
    }
  }
}

final parteResumenProvider =
    StateNotifierProvider<ParteResumenNotifier, ParteResumenState>((ref) {
      final repo = ref.watch(oficialRepositoryProvider);
      return ParteResumenNotifier(repo);
    });
