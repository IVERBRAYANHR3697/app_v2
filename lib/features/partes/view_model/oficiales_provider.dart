import 'package:ciber_parte_full/features/partes/model/oficial_model.dart';
import 'package:ciber_parte_full/features/partes/repository/parte_repository.dart';
import 'package:ciber_parte_full/features/partes/view_model/parte_provider.dart';
import 'package:ciber_parte_full/features/partes/view_model/parte_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OficialesState {
  final List<Oficial> oficiales;
  final bool isLoading;
  final bool isSaving;
  final String? error;

  OficialesState({
    required this.oficiales,
    this.isLoading = false,
    this.isSaving = false,
    this.error,
  });

  OficialesState copyWith({
    List<Oficial>? oficiales,
    bool? isLoading,
    bool? isSaving,
    String? error,
  }) {
    return OficialesState(
      oficiales: oficiales ?? this.oficiales,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: error,
    );
  }
}

class OficialesNotifier extends StateNotifier<OficialesState> {
  final ParteRepository repository;
  final Ref ref;

  OficialesNotifier(this.repository, this.ref)
    : super(OficialesState(oficiales: []));

  Future<void> fetchOficiales(int departamentoId, {bool force = false}) async {
    if (!force && state.oficiales.isNotEmpty) return;
    try {
      state = state.copyWith(isLoading: true, error: null);
      final oficiales = await repository.getOficiales(departamentoId);
      state = state.copyWith(oficiales: oficiales, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  void updateEstado(int staffId, int nuevoEstado) {
    final nuevosOficiales = state.oficiales.map((oficial) {
      if (oficial.id == staffId) {
        return oficial.copyWith(estadoId: nuevoEstado);
      }
      return oficial;
    }).toList();
    state = state.copyWith(oficiales: nuevosOficiales);
  }

  Future<void> guardarParte(int departamentoId) async {
    final fechaActual = DateTime.now().toIso8601String().substring(0, 10);

    final oficialesParaEnviar = state.oficiales.map((oficial) {
      return {
        'staff_id': oficial.id,
        'estado_id': oficial.estadoId ?? 'efectivo',
      };
    }).toList();

    final data = {
      'departamento_id': departamentoId,
      'fecha': fechaActual,
      'oficiales': oficialesParaEnviar,
    };

    try {
      state = state.copyWith(isSaving: true, error: null);
      await repository.guardarParte(data);
      ref
          .read(partesFechaProvider.notifier)
          .fetchPartesPorFecha(DateTime.now(), departamentoId, force: true);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isSaving: false);
    }
  }

  Future<void> actualizarParte({
    required int parteId,
    required int departamentoId,
  }) async {
    final oficialesParaEnviar = state.oficiales.map((o) {
      return {'staff_id': o.id, 'estado_id': o.estadoId ?? 'efectivo'};
    }).toList();

    final data = {
      'departamento_id': departamentoId,
      'oficiales': oficialesParaEnviar,
    };

    try {
      state = state.copyWith(isSaving: true, error: null);
      await repository.actualizarParte(parteId, data);
      ref
          .read(partesFechaProvider.notifier)
          .fetchPartesPorFecha(DateTime.now(), departamentoId, force: true);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isSaving: false);
    }
  }
}

final oficialesProvider =
    StateNotifierProvider<OficialesNotifier, OficialesState>((ref) {
      final repository = ref.watch(oficialRepositoryProvider);
      return OficialesNotifier(repository, ref);
    });
