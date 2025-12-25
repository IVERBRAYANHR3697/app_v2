import 'package:ciber_parte_full/config/theme/colors.dart';
import 'package:ciber_parte_full/features/estados/view/estado_form_screen.dart';
import 'package:ciber_parte_full/features/estados/viewmodel/estado_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EstadoListScreen extends ConsumerWidget {
  final int departamentoId;
  const EstadoListScreen({Key? key, required this.departamentoId})
    : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estadoState = ref.watch(estadosProvider);
    final notifier = ref.read(estadosProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    ref.listen<EstadosState>(estadosProvider, (prev, next) {
      // 🔴 Mostrar error
      if (next.error != null && next.error != prev?.error) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(next.error!),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
          ref.read(estadosProvider.notifier).clearError();
        });
      }

      final bool wasLoading = prev?.isLoading == true;
      final bool isNowIdle = next.isLoading == false && next.error == null;

      if (wasLoading &&
          isNowIdle &&
          next.estados.length > (prev?.estados.length ?? 0)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Estado registrado correctamente'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        });
      }
    });

    const Set<String> kEstadosBloqueados = {
      'ASISTEN',
      'VACACIÓN',
      'BAJA MÉDICA',
      'PERMISO',
      'PERMISO CUMPLEAÑOS',
      'PERMISO PATERNIDAD',
      'PERMISO MATRIMONIO',
      'COMISION COMANDO',
      'EFECTIVO REAL',
    };

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!estadoState.isLoading && estadoState.estados.isEmpty) {
        notifier.fetchEstados(departamentoId);
      }
    });

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: FlexibleSpaceBar(
          centerTitle: true,
          title: Text(
            'Estados',
            style: textTheme.titleLarge!.copyWith(
              fontSize: 22,
              color: Colors.white,
            ),
          ),
          background: Container(color: AppColors.azulAviacionOscuro),
        ),
      ),
      body: Builder(
        builder: (context) {
          if (estadoState.isLoading && estadoState.estados.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (estadoState.estados.isEmpty) {
            return const Center(child: Text('No hay estados.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            physics: const BouncingScrollPhysics(),
            itemCount: estadoState.estados.length,
            itemBuilder: (context, index) {
              final estado = estadoState.estados[index];
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(
                    color: Color.fromARGB(255, 119, 119, 119),
                    width: 1,
                  ),
                ),
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                child: ListTile(
                  title: Text(
                    estado.nombre,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Grupo: TABLA ${estado.grupoTabla ?? '1'}'),
                  trailing: kEstadosBloqueados.contains(estado.nombre)
                      ? null
                      : IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.blue,
                          ),
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EstadoFormScreen(
                                  estado: estado,
                                  departamentoId: departamentoId,
                                ),
                              ),
                            );
                            if (result != null) {
                              ref
                                  .read(estadosProvider.notifier)
                                  .fetchEstados(departamentoId, force: true);
                            }
                          },
                        ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EstadoFormScreen(departamentoId: departamentoId),
            ),
          );
          if (result != null) {
            ref
                .read(estadosProvider.notifier)
                .fetchEstados(departamentoId, force: true);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
