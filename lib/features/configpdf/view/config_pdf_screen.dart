

import 'package:ciber_parte_full/core/storage/shared_provider.dart';
import 'package:ciber_parte_full/features/configpdf/viewmodel/config_pdf_provider.dart';
import 'package:ciber_parte_full/features/shared/widgets/side_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ciber_parte_full/config/theme/colors.dart';

class ConfigScreen extends ConsumerStatefulWidget {
  const ConfigScreen({super.key});

  @override
  ConsumerState<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends ConsumerState<ConfigScreen> {
  final _tg = TextEditingController();
  final _t1 = TextEditingController();
  final _t2 = TextEditingController();
  final _t3 = TextEditingController();
  final _codigo = TextEditingController();
  final _staffGeneral = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final userInfo = await ref.read(userInfoProvider.future);
      final deptIdStr = userInfo['department_id'];
      if (deptIdStr != null && deptIdStr.isNotEmpty) {
        final int deptId = int.parse(deptIdStr);
        ref.read(configProvider.notifier).fetchConfig(deptId);
        ref.refresh(staffElegiblesProvider(deptId));
      }
    });
  }

  InputDecoration _customInputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      hintText: label,
      prefixIcon: Icon(icon, color: Colors.grey[700]),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade500, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.3),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.3),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userInfoAsync = ref.watch(userInfoProvider);
    final state = ref.watch(configProvider);
    final textTheme = Theme.of(context).textTheme;
    final scaffoldKey = GlobalKey<ScaffoldState>();

    return userInfoAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, _) =>
          Scaffold(body: Center(child: Text('Error al cargar usuario: $err'))),
      data: (userInfo) {
        final deptIdStr = userInfo['department_id'];
        if (deptIdStr == null || deptIdStr.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('No se encontró department_id')),
          );
        }

        final int departamentoId = int.parse(deptIdStr);

        final staffAsync = ref.watch(staffElegiblesProvider(departamentoId));

        final cfg = state.config;
        if (cfg != null) {
          _tg.text = cfg.tituloGeneral;
          _t1.text = cfg.tituloTabla1;
          _t2.text = cfg.tituloTabla2;
          _t3.text = cfg.tituloTabla3;
          _codigo.text = cfg.codigo;
          _staffGeneral.text = cfg.staffGeneral;
        }

        return Scaffold(
          backgroundColor: Colors.grey.shade100,
          drawer: SideMenu(scaffoldKey: scaffoldKey),
          appBar: AppBar(
            iconTheme: const IconThemeData(color: Colors.white),
            centerTitle: true,
            title: const Text(
              'Configuración PDF',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: AppColors.azulAviacionOscuro,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (state.isLoading)
                    const LinearProgressIndicator(minHeight: 2),
                  const SizedBox(height: 20),

                  TextField(
                    controller: _tg,
                    textCapitalization: TextCapitalization.characters,
                    decoration: _customInputDecoration(
                      label: 'Título Parte detallado',
                      icon: Icons.table_chart_outlined,
                    ),
                    maxLines: 5,
                    onChanged: (v) => _tg.value = _tg.value.copyWith(
                      text: v.toUpperCase(),
                      selection: TextSelection.collapsed(offset: v.length),
                    ),
                  ),
                  const SizedBox(height: 16),

                  
                  TextField(
                    controller: _t1,
                    textCapitalization: TextCapitalization.characters,
                    decoration: _customInputDecoration(
                      label: 'Título tabla 1',
                      icon: Icons.table_chart_outlined,
                    ),
                    onChanged: (v) => _t1.value = _t1.value.copyWith(
                      text: v.toUpperCase(),
                      selection: TextSelection.collapsed(offset: v.length),
                    ),
                  ),
                  const SizedBox(height: 16),


                  TextField(
                    controller: _t2,
                    textCapitalization: TextCapitalization.characters,
                    decoration: _customInputDecoration(
                      label: 'Título tabla 2',
                      icon: Icons.table_chart_outlined,
                    ),
                    onChanged: (v) => _t2.value = _t2.value.copyWith(
                      text: v.toUpperCase(),
                      selection: TextSelection.collapsed(offset: v.length),
                    ),
                  ),
                  const SizedBox(height: 16),

               
                  TextField(
                    controller: _t3,
                    textCapitalization: TextCapitalization.characters,
                    decoration: _customInputDecoration(
                      label: 'Título tabla 3',
                      icon: Icons.table_chart_outlined,
                    ),
                    onChanged: (v) => _t3.value = _t3.value.copyWith(
                      text: v.toUpperCase(),
                      selection: TextSelection.collapsed(offset: v.length),
                    ),
                  ),
                  const SizedBox(height: 16),

            
                  TextField(
                    controller: _codigo,
                    textCapitalization: TextCapitalization.characters,
                    decoration: _customInputDecoration(
                      label: 'Rubrica',
                      icon: Icons.code,
                    ),
                    onChanged: (v) => _codigo.value = _codigo.value.copyWith(
                      text: v,
                      selection: TextSelection.collapsed(offset: v.length),
                    ),
                  ),
                  const SizedBox(height: 16),

                  staffAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Text(
                      'Error al cargar staff: $err',
                      style: const TextStyle(color: Colors.red),
                    ),
                    data: (staffList) {
                      return DropdownButtonFormField<String>(
                        value: _staffGeneral.text.isNotEmpty
                            ? _staffGeneral.text
                            : null,
                        decoration: InputDecoration(
                          labelText: 'Comandante',
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                          hintText: '...',
                          hintStyle: TextStyle(fontSize: 8),
                          prefixIcon: Icon(
                            Icons.person,
                            color: Colors.grey[700],
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.grey.shade300,
                              width: 1.2,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.grey.shade500,
                              width: 1.4,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 1.3,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.red,
                              width: 1.3,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                        items: staffList
                            .map(
                              (s) => DropdownMenuItem<String>(
                                value: s.text,
                                child: Text(
                                  s.text,
                                  style: const TextStyle(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) _staffGeneral.text = value;
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.azulAviacionOscuro,
                      minimumSize: const Size(200, 45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: state.isLoading
                        ? null
                        : () async {
                            await ref
                                .read(configProvider.notifier)
                                .updateConfig(
                                  departamentoId: departamentoId,
                                  tituloGeneral: _tg.text.trim(),
                                  tituloTabla1: _t1.text.trim(),
                                  tituloTabla2: _t2.text.trim(),
                                  tituloTabla3: _t3.text.trim(),
                                  codigo: _codigo.text.trim(),
                                  staffGeneral: _staffGeneral.text.trim(),
                                );

                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Configuración actualizada.'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          },
                    icon: const Icon(Icons.save, color: Colors.white),
                    label: Text(
                      'Actualizar',
                      style: textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  if (state.error != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      state.error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _tg.dispose();
    _t1.dispose();
    _t2.dispose();
    _t3.dispose();
    _codigo.dispose();
    _staffGeneral.dispose();
    super.dispose();
  }
}
