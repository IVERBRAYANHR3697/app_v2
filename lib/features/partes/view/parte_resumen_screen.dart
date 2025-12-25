import 'package:animate_do/animate_do.dart';
import 'package:ciber_parte_full/config/theme/colors.dart';
import 'package:ciber_parte_full/core/storage/shared_provider.dart';
import 'package:ciber_parte_full/features/partes/model/parte_resumen_model.dart';
import 'package:ciber_parte_full/features/partes/view/parte_resumen_generate_pdf.dart';
import 'package:ciber_parte_full/features/partes/view_model/parte_resumen_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DatePickerField extends StatelessWidget {
  final String label;
  final DateTime? selectedDate;
  final void Function(DateTime?) onDateSelected;
  final bool enabled;

  const DatePickerField({
    super.key,
    required this.label,
    required this.selectedDate,
    required this.onDateSelected,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled
          ? () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate ?? now,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );

              if (picked != null) {
                onDateSelected(picked);
              }
            }
          : null,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 10,
            horizontal: 12,
          ),
          hintText: label,
          hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.black),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.black),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.black, width: 1.5),
          ),
        ),
        child: Text(
          selectedDate != null
              ? "${selectedDate!.day.toString().padLeft(2, '0')}/${selectedDate!.month.toString().padLeft(2, '0')}/${selectedDate!.year}"
              : '',
          style: const TextStyle(fontSize: 13),
        ),
      ),
    );
  }
}

class ParteResumenScreen extends ConsumerStatefulWidget {
  final int parteId;
  final bool approved;
  const ParteResumenScreen({
    super.key,
    required this.parteId,
    required this.approved,
  });

  @override
  ConsumerState<ParteResumenScreen> createState() => _ParteResumenScreenState();
}

class _ParteResumenScreenState extends ConsumerState<ParteResumenScreen> {
  final Map<int, TextEditingController> _inicioControllers = {};
  final Map<int, TextEditingController> _finControllers = {};
  bool verDetalle = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(parteResumenProvider.notifier)
          .fetchResumen(widget.parteId, force: true, silent: false);
    });
  }

  @override
  void dispose() {
    for (var c in _inicioControllers.values) {
      c.dispose();
    }
    for (var c in _finControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _refresh() async {
    await ref
        .read(parteResumenProvider.notifier)
        .fetchResumen(widget.parteId, force: true, silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final resumenState = ref.watch(parteResumenProvider);
    final resumenNotifier = ref.read(parteResumenProvider.notifier);
    final userInfo = ref.watch(userInfoProvider).value;

    ref.listen<ParteResumenState>(parteResumenProvider, (prev, next) {
      if (prev?.isUpdating == true && next.isUpdating == false) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (next.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('❌ Error al actualizar: ${next.error}'),
                backgroundColor: Colors.red,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ Fechas actualizadas correctamente'),
                backgroundColor: Colors.green,
              ),
            );
          }
        });
      }
    });

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                icon: Icon(Icons.print_outlined),
                tooltip: 'Imprimir',
                onPressed: widget.approved
                    ? () async {
                        if (resumenState.resumen != null) {
                          try {
                            await generatePartePDF(
                              parte: resumenState.resumen!,
                              titulo: userInfo?['department'],
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error al generar PDF: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'El resumen aún no está disponible.',
                              ),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        }
                      }
                    : null,
              ),
              (userInfo?['role'] == 'comand')
                  ? SizedBox.shrink()
                  : IconButton(
                      icon: Icon(
                        verDetalle
                            ? Icons.remove_red_eye_outlined
                            : Icons.edit_outlined,
                      ),
                      tooltip: verDetalle ? 'Editar' : 'Ver solo',
                      onPressed: () {
                        setState(() {
                          verDetalle = !verDetalle;
                        });
                      },
                    ),
            ],
            centerTitle: true,
            iconTheme: IconThemeData(color: Colors.white),
            title: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: FadeIn(
                key: ValueKey<bool>(verDetalle),
                child: Text(
                  verDetalle
                      ? 'Resumen Parte #${widget.parteId}'
                      : 'Demostración de parte',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),

            backgroundColor: AppColors.azulAviacionOscuro,
          ),
          body: resumenState.isLoading
              ? const Center(child: CircularProgressIndicator())
              : resumenState.error != null
              ? Center(child: Text(resumenState.error!))
              : Builder(
                  builder: (context) {
                    if ((resumenState.resumen == null ||
                            resumenState.resumen!.parte.id != widget.parteId) &&
                        !resumenState.isLoading) {
                      Future.microtask(
                        () => resumenNotifier.fetchResumen(
                          widget.parteId,
                          force: true,
                          silent: false,
                        ),
                      );
                    }

                    if (resumenState.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (resumenState.error != null) {
                      return Center(child: Text(resumenState.error!));
                    } else if (resumenState.resumen != null) {
                      return RefreshIndicator.adaptive(
                        onRefresh: _refresh,
                        edgeOffset: 0,
                        displacement: 40,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 900),
                          child: FadeInUp(
                            key: ValueKey<bool>(verDetalle),
                            child: _buildContenido(
                              resumenState.resumen!,
                              userInfo?['department'],
                            ),
                          ),
                        ),
                      );
                    } else {
                      return const Center(child: Text("Sin datos"));
                    }
                  },
                ),

          floatingActionButton:
              (userInfo?['role'] == 'comand' || widget.approved)
              ? null
              : (verDetalle
                    ? FloatingActionButton(
                        onPressed: () async {
                          DateTime dateOnly(DateTime d) =>
                              DateTime(d.year, d.month, d.day);
                          DateTime? parseDateOnly(String? s) {
                            if (s == null || s.trim().isEmpty) return null;
                            final d = DateTime.tryParse(s.trim());
                            return d == null ? null : dateOnly(d);
                          }

                          final List<Map<String, dynamic>> dataAEnviar = [];

                          for (final entry in _inicioControllers.entries) {
                            final id = entry.key;
                            final controllerInicio = entry.value;
                            final controllerFin = _finControllers[id];

                            final String? inicioText =
                                controllerInicio.text.isNotEmpty
                                ? controllerInicio.text
                                : null;
                            final String? finText =
                                (controllerFin?.text.isNotEmpty ?? false)
                                ? controllerFin!.text
                                : null;

                            final DateTime? inicio = parseDateOnly(inicioText);
                            final DateTime? fin = parseDateOnly(finText);

                            if (inicio != null &&
                                fin != null &&
                                fin.isBefore(inicio)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'La fecha de fin no puede ser anterior a la fecha de inicio.',
                                  ),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                              return;
                            }

                            dataAEnviar.add({
                              'parte_detalle_id': id,
                              'fecha_inicio': inicioText,
                              'fecha_fin': finText,
                            });
                          }

                          await ref
                              .read(parteResumenProvider.notifier)
                              .actualizarFechas(dataAEnviar);
                        },
                        child: const Icon(Icons.save_outlined),
                      )
                    : null),
        ),

        if (resumenState.isUpdating)
          Container(
            color: Colors.black.withValues(alpha: 0.5),
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  InputDecoration customInputDecoration({String? hintText}) {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      hintText: hintText,
      hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.black),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.black),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.black, width: 1.5),
      ),
    );
  }

  Widget _buildContenido(ParteResumen resumen, String? userInfo) {
    return SingleChildScrollView(
      primary: true,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fecha: ${resumen.parte.fecha}',
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 8),
          const SizedBox(height: 4),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  'PARTE DIARIO DEL ${userInfo ?? ''}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          for (final tabla in resumen.tablas.entries.toList().reversed) ...[
            Text(
              tabla.value.subtitulo ?? '',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontStyle: FontStyle.italic,
              ),
            ),

            const SizedBox(height: 8),
            _buildTabla(tabla.value.datos),
            const SizedBox(height: 20),
          ],

          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text('DEMOSTRACIÓN', style: TextStyle(fontSize: 15)),
            ],
          ),
          const SizedBox(height: 8),

          for (final seccion in resumen.detallesPersonal) ...[
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 6),
              child: Row(
                children: [
                  const SizedBox(width: 6),
                  Text(
                    seccion.seccion.nombre,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            for (final estado in seccion.estados) ...[
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 2),
                child: Text(
                  estado.estado,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              for (final p in estado.personas)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          p.nombreCompleto,
                          style: const TextStyle(fontSize: 10),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Inicio
                      Expanded(
                        child: Builder(
                          builder: (_) {
                            _inicioControllers.putIfAbsent(
                              p.parteDetalleId,
                              () => TextEditingController(
                                text: p.fechaInicio ?? '',
                              ),
                            );
                            final selected =
                                _inicioControllers[p.parteDetalleId]!
                                    .text
                                    .isNotEmpty
                                ? DateTime.tryParse(
                                    _inicioControllers[p.parteDetalleId]!.text,
                                  )
                                : null;
                            return DatePickerField(
                              enabled: verDetalle,
                              label: 'Desde',
                              selectedDate: selected,
                              onDateSelected: (date) {
                                if (date != null) {
                                  _inicioControllers[p.parteDetalleId]?.text =
                                      date.toIso8601String();
                                  setState(() {});
                                }
                              },
                            );
                          },
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Fin
                      Expanded(
                        child: Builder(
                          builder: (_) {
                            _finControllers.putIfAbsent(
                              p.parteDetalleId,
                              () =>
                                  TextEditingController(text: p.fechaFin ?? ''),
                            );
                            final selected =
                                _finControllers[p.parteDetalleId]!
                                    .text
                                    .isNotEmpty
                                ? DateTime.tryParse(
                                    _finControllers[p.parteDetalleId]!.text,
                                  )
                                : null;
                            return DatePickerField(
                              enabled: verDetalle,
                              label: 'Hasta',
                              selectedDate: selected,
                              onDateSelected: (date) {
                                if (date != null) {
                                  _finControllers[p.parteDetalleId]?.text = date
                                      .toIso8601String();
                                  setState(() {});
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
            ],

            const Divider(height: 18),
          ],

        ],
      ),
    );
  }

  Widget _buildTabla(List<TablaFila> filas) {
    final columnas = filas.isNotEmpty
        ? filas.first.valores.keys.where((k) => k != 'TOTAL').toList()
        : [];

    return Table(
      border: TableBorder.all(color: Colors.black, width: 1),
      columnWidths: {
        0: FlexColumnWidth(2),
        for (var i = 1; i <= columnas.length; i++) i: FlexColumnWidth(1),
        columnas.length + 1: FlexColumnWidth(1),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(color: Colors.grey.shade300),
          children: [
            Padding(
              padding: const EdgeInsets.all(4),
              child: Center(
                child: Text(
                  'DETALLE',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ),
            ...columnas.map(
              (c) => Padding(
                padding: const EdgeInsets.all(4),
                child: Center(
                  child: Text(
                    c,
                    maxLines: 2,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(4),
              child: Text(
                'TOTAL',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),

        ...filas.map(
          (fila) => TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.all(4),
                child: Text(fila.detalle, style: TextStyle(fontSize: 10)),
              ),
              ...columnas.map(
                (cat) => Padding(
                  padding: const EdgeInsets.all(4),
                  child: Center(
                    child: Text(
                      fila.valores[cat].toString(),
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(4),
                child: Center(
                  child: Text(
                    fila.valores['TOTAL']?.toString() ?? '0',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
