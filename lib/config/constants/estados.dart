import 'package:flutter_riverpod/flutter_riverpod.dart';

class EstadosParteNotifier extends StateNotifier<List<String>> {
  EstadosParteNotifier() : super([
    'ASISTEN',
    'LETRA"E"',
    'EFECTIVO REAL',
    'ART. 118. LOFA',
    'COMISION MINDEF.',
    'VACACION',
    'COMISION VIDECODI',
    'BAJA MEDICA',
    'COMISION COMANJEFE',
    'SERVICIO INTERNO',
    'PERMISO CUENTA VACACION',
    'FISCALIA VIACHA',
    'PERMISO MATRIMONIO',
    'PERMISO PATERNIDAD',
    'PERMISO CUMPLEAÑOS',
    'DIF. FILIALES COE.',
  ]);

  void agregarEstado(String nuevoEstado) {
    if (!state.contains(nuevoEstado)) {
      state = [...state, nuevoEstado];
    }
  }

  void eliminarEstado(String estado) {
    state = state.where((e) => e != estado).toList();
  }
}

final estadosParteProvider = StateNotifierProvider<EstadosParteNotifier, List<String>>((ref) {
  return EstadosParteNotifier();
});
