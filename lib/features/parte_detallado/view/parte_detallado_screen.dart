import 'package:ciber_parte_full/config/theme/colors.dart';
import 'package:ciber_parte_full/core/storage/shared_provider.dart';
import 'package:ciber_parte_full/features/parte_detallado/view/parte_detallado_generate_pdf.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/parte_detallado_model.dart';
import '../view_model/parte_detallado_provider.dart';

class ParteDetalladoScreen extends ConsumerStatefulWidget {
  final int parteId;
  const ParteDetalladoScreen({super.key, required this.parteId});

  @override
  ConsumerState<ParteDetalladoScreen> createState() =>
      _ParteDetalladoScreenState();
}

class _ParteDetalladoScreenState extends ConsumerState<ParteDetalladoScreen> {
  final Map<String, List<String>> _extraColumns = {};

  final List<GlobalKey<_EstadoTablaState>> _tablaKeys = [];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(parteDetalladoProvider);
    final notifier = ref.read(parteDetalladoProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final userInfo = ref.watch(userInfoProvider).value;

    if (!state.isLoading && state.data == null && state.error == null) {
      Future.microtask(() => notifier.fetchParteDetallado(widget.parteId));
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'Parte Detallado #${widget.parteId}',
          style: textTheme.titleLarge!.copyWith(
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.azulAviacionOscuro,
        actions: [
          IconButton(
            tooltip: 'Imprimir PDF',
            icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
            onPressed: () async {
              final parte = ref.read(parteDetalladoProvider).data;
              if (parte != null) {
                await generateParteDetalladoPDF(parte: parte);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('No hay datos para imprimir'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref
              .read(parteDetalladoProvider.notifier)
              .fetchParteDetallado(widget.parteId);
        },
        child: Builder(
          builder: (context) {
            if (state.isLoading) {
              // Lista vacía pero "arrastrable" para poder refrescar
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 220),
                  Center(child: CircularProgressIndicator()),
                ],
              );
            }

            if (state.error != null) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  const SizedBox(height: 120),
                  Center(
                    child: Column(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red, size: 36),
                        const SizedBox(height: 8),
                        Text('Error: ${state.error}'),
                        const SizedBox(height: 8),
                        const Text('Desliza hacia abajo para reintentar.'),
                      ],
                    ),
                  ),
                ],
              );
            }

            if (state.data == null) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('Sin datos')),
                ],
              );
            }

            final parte = state.data!;
            _tablaKeys.clear();

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'PARTE DETALLADO DEL ${parte.departamentoName}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Fecha: ${parte.date.toLocal().toString().split(' ').first}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),

                for (final est in parte.estados)
                  _buildEstadoSection(parte, est),
              ],
            );
          },
        ),
      ),

      floatingActionButton: (userInfo?['role'] == 'comand')
          ? null
          : FloatingActionButton.extended(
              icon: const Icon(Icons.save),
              label: const Text('Guardar'),
              onPressed: () async {
                final notifier = ref.read(parteDetalladoProvider.notifier);
                final List<Map<String, dynamic>> extras = [];
                for (final key in _tablaKeys) {
                  final state = key.currentState;
                  if (state != null) {
                    extras.addAll(state.collectExtras());
                  }
                }

                /* for (final key in _tablaKeys) {
              extras.addAll(key.currentState!.collectExtras());
            } */

                try {
                  await notifier.saveExtras(widget.parteId, extras);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('✅ Cambios guardados'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('⚠️ Error al guardar: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
            ),
    );
  }

  Widget _buildEstadoSection(ParteDetallado parte, EstadoDetalle estado) {
    final existingCols = <String>{
      for (final s in estado.staff)
        ...s.extras.map((e) => (e as Map<String, dynamic>)['clave'] as String),
    }.toList();

    _extraColumns.putIfAbsent(estado.estado, () => existingCols);

    final key = GlobalKey<_EstadoTablaState>();
    _tablaKeys.add(key);

    return _EstadoTabla(
      key: key,
      estado: estado,
      parteDate: parte.date,
      extraColumns: _extraColumns[estado.estado]!,
      onAddColumn: () async {
        final name = await _pedirNombreColumna(context);
        if (name != null && name.trim().isNotEmpty) {
          setState(() {
            _extraColumns[estado.estado]!.add(name.trim());
          });
        }
      },
      onRemoveColumn: (colName) {
        setState(() {
          _extraColumns[estado.estado]!.remove(colName);
        });
      },
      unidadMilitar: parte.departamentoName,
    );
  }

  Future<String?> _pedirNombreColumna(BuildContext context) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nombre de la nueva columna'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Ej: Diagnóstico'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.toUpperCase()),
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }
}

/// ---------------- TABLA POR ESTADO ---------------------

class _EstadoTabla extends StatefulWidget {
  final EstadoDetalle estado;
  final DateTime parteDate;
  final List<String> extraColumns;
  final VoidCallback onAddColumn;
  final void Function(String) onRemoveColumn;
  final String unidadMilitar;

  const _EstadoTabla({
    super.key,
    required this.estado,
    required this.parteDate,
    required this.extraColumns,
    required this.onAddColumn,
    required this.onRemoveColumn,
    required this.unidadMilitar,
  });

  @override
  State<_EstadoTabla> createState() => _EstadoTablaState();
}

class _EstadoTablaState extends State<_EstadoTabla> {
  final Map<String, Map<int, TextEditingController>> _controllers = {};

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  @override
  void didUpdateWidget(covariant _EstadoTabla oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.extraColumns.length != widget.extraColumns.length) {
      _initControllers();
    }
  }

  void _initControllers() {

    final existing = Set<String>.from(widget.extraColumns);
    final toRemove = _controllers.keys
        .where((k) => !existing.contains(k))
        .toList();
    for (final k in toRemove) {
      _controllers.remove(k);
    }

    for (final col in widget.extraColumns) {
      _controllers.putIfAbsent(col, () => {});
      for (final s in widget.estado.staff) {
        final match = (s.extras).cast<Map<String, dynamic>>().firstWhere(
          (ex) => ex['clave'] == col,
          orElse: () => {'valor': ''},
        );
        _controllers[col]![s.detalleId] = TextEditingController(
          text: match['valor'] as String? ?? '',
        );
      }
    }
  }

  bool _isColumnEmpty(String col) {
    final map = _controllers[col];
    if (map == null) return true;
    for (final c in map.values) {
      if (c.text.trim().isNotEmpty) return false;
    }
    return true;
  }

  List<Map<String, dynamic>> collectExtras() {
    final result = <Map<String, dynamic>>[];
    for (final col in widget.extraColumns) {
      _controllers[col]!.forEach((detalleId, controller) {
        final text = controller.text.trim();
        if (text.isNotEmpty) {
          result.add({
            'parte_detalle_id': detalleId,
            'clave': col,
            'valor': text,
          });
        }
      });
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final baseColumns = const [
      DataColumn(label: Text('N°')),
      DataColumn(label: Text('Fecha')),
      DataColumn(label: Text('Unidad Militar')),
      DataColumn(label: Text('Grado')),
      DataColumn(label: Text('Nombre Completo')),
    ];

    final dynamicCols = widget.extraColumns.map((name) {
      return DataColumn(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(name),
            const SizedBox(width: 6),
            Tooltip(
              message: 'Eliminar columna (si está vacía)',
              child: InkWell(
                onTap: () {
                  if (_isColumnEmpty(name)) {
                    widget.onRemoveColumn(name);
                    setState(() {
                      _controllers.remove(name);
                    });
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'No se puede eliminar: la columna tiene datos.',
                        ),
                        backgroundColor: Colors.amber,
                      ),
                    );
                  }
                },
                child: const Padding(
                  padding: EdgeInsets.all(4.0),
                  child: Icon(Icons.delete_outline , size: 16, color: Colors.red,),
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey.shade500, width: 1.4),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.estado.estado,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: 'Agregar columna',
                  onPressed: widget.onAddColumn,
                ),
              ],
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [...baseColumns, ...dynamicCols],
                rows: List.generate(widget.estado.staff.length, (index) {
                  final s = widget.estado.staff[index];
                  final baseCells = [
                    DataCell(Text('${index + 1}')),
                    DataCell(
                      Text(
                        widget.parteDate.toLocal().toString().split(' ').first,
                      ),
                    ),
                    DataCell(Text(widget.unidadMilitar)),
                    DataCell(Text(s.grade)),
                    DataCell(Text('${s.name} ${s.patSurname} ${s.matSurname}')),
                  ];

                  final extraCells = widget.extraColumns.map((col) {
                    final c = _controllers[col]![s.detalleId]!;
                    return DataCell(
                      TextField(
                        key: ValueKey('${col}_${s.detalleId}'),
                        controller: c,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 4),
                        ),
                      ),
                    );
                  }).toList();

                  return DataRow(cells: [...baseCells, ...extraCells]);
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
