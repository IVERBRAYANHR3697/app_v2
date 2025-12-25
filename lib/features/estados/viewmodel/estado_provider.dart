import 'package:ciber_parte_full/features/estados/model/estado_model.dart';
import 'package:ciber_parte_full/features/estados/repository/estados_repository.dart';
import 'package:ciber_parte_full/features/estados/viewmodel/estado_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EstadosState {
  final List<Estado> estados;
  final bool isLoading;
  final String? error;

  EstadosState({required this.estados, this.isLoading = false, this.error});

  EstadosState copyWith({
    List<Estado>? estados,
    bool? isLoading,
    String? error,
  }) {
    return EstadosState(
      estados: estados ?? this.estados,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class EstadosNotifier extends StateNotifier<EstadosState> {
  final EstadoRepository repository;

  EstadosNotifier(this.repository) : super(EstadosState(estados: []));

  Future<void> fetchEstados(int departamentoId, {bool force = false}) async {
    if (!force && state.estados.isNotEmpty) return;

    try {
      state = state.copyWith(isLoading: true, error: null);
      final estados = await repository.getEstados(departamentoId);
      state = state.copyWith(estados: estados, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> createEstado({
    required int? departamentoId,
    required String nombre,
    required String grupoTabla,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final nuevo = await repository.createEstado(
        departamentoId: departamentoId,
        nombre: nombre.toUpperCase(),
        grupoTabla: grupoTabla,
      );
      state = state.copyWith(
        estados: [...state.estados, nuevo],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> updateEstado({
    required int id,
    int? departamentoId,
    String? nombre,
    String? grupoTabla,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final actualizado = await repository.updateEstado(
        id: id,
        departamentoId: departamentoId,
        nombre: nombre?.toUpperCase(),
        grupoTabla: grupoTabla,
      );

      final updatedList = state.estados.map((e) {
        return e.id == id ? actualizado : e;
      }).toList();

      state = state.copyWith(estados: updatedList, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final estadosProvider = StateNotifierProvider<EstadosNotifier, EstadosState>((
  ref,
) {
  final repository = ref.watch(estadoRepositoryProvider);
  return EstadosNotifier(repository);
});
