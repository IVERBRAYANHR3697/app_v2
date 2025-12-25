import 'package:ciber_parte_full/config/theme/colors.dart';
import 'package:ciber_parte_full/features/estados/model/estado_model.dart';
import 'package:ciber_parte_full/features/estados/viewmodel/estado_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EstadoFormScreen extends ConsumerStatefulWidget {
  final Estado? estado;
  final int? departamentoId; 
  const EstadoFormScreen({this.estado, this.departamentoId, Key? key})
      : super(key: key);

  @override
  ConsumerState<EstadoFormScreen> createState() => _EstadoFormScreenState();
}

class _EstadoFormScreenState extends ConsumerState<EstadoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreCtrl;
  String _grupoTabla = '1';

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.estado?.nombre ?? '');
    _grupoTabla = widget.estado?.grupoTabla ?? '1';
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final estadosState = ref.watch(estadosProvider);
    final estadosNotifier = ref.read(estadosProvider.notifier);

    final bool isLoading = estadosState.isLoading;

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color:Colors.white),
        backgroundColor: AppColors.azulAviacionOscuro,
      centerTitle: true,
        title: Text(widget.estado == null ? 'Nuevo Estado' : 'Editar Estado', style: TextStyle(color: Colors.white),),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nombreCtrl,
                decoration: InputDecoration(
                  labelText: 'Nombre',
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Colors.black,
                      width: 1.0,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Colors.black,
                      width: 1.0,
                    ),
                  ),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo requerido' : null,
                enabled: !isLoading,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _grupoTabla,
                decoration: InputDecoration(
                  labelText: 'Tabla',
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Colors.black,
                      width: 1.0,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Colors.black,
                      width: 1.0,
                    ),
                  ),
                ),
                items:  [
                  DropdownMenuItem(value: '1', child: Text('TABLA 1', style: TextStyle(fontSize: 16),)),
                  DropdownMenuItem(value: '2', child: Text('TABLA 2', style: TextStyle(fontSize: 16),)),
                  DropdownMenuItem(value: '3', child: Text('TABLA 3', style: TextStyle(fontSize: 16),)),
                ],
                onChanged: isLoading
                    ? null
                    : (val) => setState(() => _grupoTabla = val ?? '1'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(
                      AppColors.azulAviacionOscuro,
                    ),
                  ),
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;

                          if (widget.estado == null) {
                            await estadosNotifier.createEstado(
                              departamentoId: widget.departamentoId,
                              nombre: _nombreCtrl.text.trim(),
                              grupoTabla: _grupoTabla,
                            );
                          } else {
                            await estadosNotifier.updateEstado(
                              id: widget.estado!.id,
                              departamentoId: widget.departamentoId,
                              nombre: _nombreCtrl.text.trim(),
                              grupoTabla: _grupoTabla,
                            );
                          }

                          if (!mounted) return;
                          Navigator.pop(context, true);
                        },
                  
                  child: isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          widget.estado == null ? 'Crear' : 'Actualizar',
                          style: const TextStyle(color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
