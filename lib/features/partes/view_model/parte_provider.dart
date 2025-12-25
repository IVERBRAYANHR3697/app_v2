import 'package:ciber_parte_full/features/partes/model/parte_model.dart';
import 'package:ciber_parte_full/features/partes/view_model/parte_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ciber_parte_full/features/partes/repository/parte_repository.dart';

class PartesFechaState {
  final List<Parte> partes;
  final bool isLoading;
  final String? error;

  PartesFechaState({required this.partes, this.isLoading = false, this.error});

  PartesFechaState copyWith({
    List<Parte>? partes,
    bool? isLoading,
    String? error,
  }) {
    return PartesFechaState(
      partes: partes ?? this.partes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class PartesFechaNotifier extends StateNotifier<PartesFechaState> {
  final ParteRepository repository;

  PartesFechaNotifier(this.repository) : super(PartesFechaState(partes: []));

  Future<void> fetchPartesPorFecha(
    DateTime fecha,
    int departamentoId, {
    bool force = false,
  }) async {

    if (!force && state.partes.isNotEmpty) {
      return;
    }

    try {
      state = state.copyWith(isLoading: true, error: null);

      final partes = await repository.getPartesPorFecha(fecha, departamentoId);

      state = state.copyWith(partes: []);
      await Future.delayed(const Duration(milliseconds: 10));

      state = state.copyWith(partes: partes, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> updateApproved({
    required int parteId,
    required bool approved,
  }) async {
    try {
      await repository.actualizarApproved(parteId, approved);

      final updatedList = state.partes.map((p) {
        if (p.id == parteId) {
          return p.copyWith(approved: approved);
        }
        return p;
      }).toList();

      state = state.copyWith(partes: updatedList);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final partesFechaProvider =
    StateNotifierProvider<PartesFechaNotifier, PartesFechaState>((ref) {
      final repository = ref.watch(
        oficialRepositoryProvider,
      ); 
      return PartesFechaNotifier(repository);
    });
