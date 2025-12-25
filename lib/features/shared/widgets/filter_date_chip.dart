import 'package:ciber_parte_full/config/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FechaSelectorChips extends StatefulWidget {
  final Function(DateTime) onFechaSeleccionada;

  const FechaSelectorChips({super.key, required this.onFechaSeleccionada});

  @override
  State<FechaSelectorChips> createState() => _FechaSelectorChipsState();
}

class _FechaSelectorChipsState extends State<FechaSelectorChips> {
  DateTime? _fechaSeleccionada;

  @override
  void initState() {
    super.initState();
    _fechaSeleccionada = DateTime.now();

    Future.microtask(() {
      widget.onFechaSeleccionada(_fechaSeleccionada!);
    });
  }

  void _seleccionarFecha(DateTime fecha) {
    setState(() {
      _fechaSeleccionada = fecha;
    });
    widget.onFechaSeleccionada(fecha);
  }

  Future<void> _mostrarDatePicker() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      _seleccionarFecha(picked);
    }
  }

  bool esMismaFecha(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final DateFormat formatter = DateFormat('yyyy-MM-dd');
    final textTheme = Theme.of(context).textTheme;

    final hoy = DateTime.now();
    final ayer = hoy.subtract(const Duration(days: 1));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Hoy'),
              selected:
                  _fechaSeleccionada != null &&
                  esMismaFecha(_fechaSeleccionada!, hoy),
              onSelected: (_) =>
                  _seleccionarFecha(DateTime(hoy.year, hoy.month, hoy.day)),
            ),
            ChoiceChip(
              label: const Text('Ayer'),
              selected:
                  _fechaSeleccionada != null &&
                  esMismaFecha(_fechaSeleccionada!, ayer),
              onSelected: (_) =>
                  _seleccionarFecha(DateTime(ayer.year, ayer.month, ayer.day)),
            ),
            ActionChip(
              label: const Text('Elegir fecha'),
              onPressed: _mostrarDatePicker,
            ),
          ],
        ),
        const SizedBox(height: 5),
        if (_fechaSeleccionada != null)
          Chip(
            label: Text(
              'Fecha: ${formatter.format(_fechaSeleccionada!)}',
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: AppColors.azulAviacionOscuro,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
      ],
    );
  }
}
