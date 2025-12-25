import 'package:ciber_parte_full/features/parte_detallado/view_model/parte_detallado_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/parte_detallado_model.dart';
import '../repository/parte_detallado_repository.dart';

class ParteDetalladoState {
  final ParteDetallado? data;
  final bool isLoading;
  final String? error;

  ParteDetalladoState({
    this.data,
    this.isLoading = false,
    this.error,
  });

  ParteDetalladoState copyWith({
    ParteDetallado? data,
    bool? isLoading,
    String? error,
  }) {
    return ParteDetalladoState(
      data: data ?? this.data,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ParteDetalladoNotifier extends StateNotifier<ParteDetalladoState> {
  final ParteDetalladoRepository repository;

  ParteDetalladoNotifier(this.repository)
      : super(ParteDetalladoState(isLoading: false));

  Future<void> fetchParteDetallado(int id) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final parte = await repository.fetchParteDetallado(id);
      state = state.copyWith(data: parte, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }
   Future<void> saveExtras(int parteId, List<Map<String, dynamic>> extras) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await repository.saveExtras(parteId, extras);

      final parte = await repository.fetchParteDetallado(parteId);
      state = state.copyWith(data: parte, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }
}

final parteDetalladoProvider =
    StateNotifierProvider<ParteDetalladoNotifier, ParteDetalladoState>((ref) {
  final repo = ref.watch(parteDetalladoRepositoryProvider);
  return ParteDetalladoNotifier(repo);
});
