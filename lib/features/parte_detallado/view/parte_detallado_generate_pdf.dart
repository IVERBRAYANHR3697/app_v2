import 'package:ciber_parte_full/features/parte_detallado/model/parte_detallado_model.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> generateParteDetalladoPDF({required ParteDetallado parte}) async {
  final pdf = pw.Document();

  final formattedDate = DateFormat(
    "d 'de' MMMM y",
    'es_ES',
  ).format(parte.date.toLocal());

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.letter.landscape,
      margin: const pw.EdgeInsets.all(24),
      build: (context) {
        return [
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                children: [
                  pw.Text(
                    'COMANDO GENERAL DEL EJÉRCITO',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                  pw.Text(
                    parte.departamentoName,
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                  pw.RichText(
                    text: pw.TextSpan(
                      text: 'BOLIVIA',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 10,
                        decoration: pw.TextDecoration.underline,
                        decorationColor: PdfColors.black,
                        decorationStyle: pw.TextDecorationStyle.solid,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Center(
            child: pw.Column(
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        parte.tituloGeneral ?? '',
                        textAlign: pw.TextAlign.left,
                        style: pw.TextStyle(
                          fontSize: 12,
                          fontWeight: pw.FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 8),
                pw.Text(
                  'PARTE DETALLADO DEL ${parte.departamentoName}',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    decoration: pw.TextDecoration.underline,
                    decorationColor: PdfColors.black,
                    decorationStyle: pw.TextDecorationStyle.solid,
                  ),
                ),
                pw.SizedBox(height: 4),
              ],
            ),
          ),
          pw.SizedBox(height: 20),

          ...parte.estados
              .map(
                (estado) => [
                  pw.Text(
                    estado.estado,
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  _buildEstadoTable(estado, parte.date, parte.departamentoName),
                  pw.SizedBox(height: 20),
                ],
              )
              .expand((w) => w),
        ];
      },
    ),
  );

  await Printing.layoutPdf(
    onLayout: (PdfPageFormat format) async => pdf.save(),
  );
}

pw.Widget _buildEstadoTable(
  EstadoDetalle estado,
  DateTime parteDate,
  String departamentoName,
) {
  final baseHeaders = [
    'N°',
    'FECHA',
    'UNIDAD MILITAR',
    'GRADO',
    'NOMBRES Y APELLIDOS',
  ];

  final extras = <String>{
    for (final s in estado.staff)
      ...s.extras.map((e) => (e as Map<String, dynamic>)['clave'] as String),
  }.toList();

  final headers = [...baseHeaders, ...extras];

  final data = List<List<String>>.generate(estado.staff.length, (i) {
    final s = estado.staff[i];
    final base = [
      '${i + 1}',
      DateFormat('yyyy-MM-dd').format(parteDate.toLocal()),
      departamentoName,
      s.grade,
      '${s.name} ${s.patSurname} ${s.matSurname}',
    ];

    final extraVals = extras.map((col) {
      final match = s.extras.cast<Map<String, dynamic>>().firstWhere(
        (e) => e['clave'] == col,
        orElse: () => {'valor': ''},
      );
      return match['valor']?.toString() ?? '';
    }).toList();

    return [...base, ...extraVals];
  });

  return pw.TableHelper.fromTextArray(
    headers: headers,
    data: data,
    border: pw.TableBorder.all(),
    headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
    cellStyle: const pw.TextStyle(fontSize: 10),
    headerDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
    cellAlignment: pw.Alignment.centerLeft,
    columnWidths: {
      0: const pw.FlexColumnWidth(0.1),
      1: const pw.FlexColumnWidth(0.3),
      2: const pw.FlexColumnWidth(0.4),
      3: const pw.FlexColumnWidth(0.4),
      4: const pw.FlexColumnWidth(1.6),
    },
  );
}
