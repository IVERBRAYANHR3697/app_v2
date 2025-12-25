import 'dart:convert';
import 'package:ciber_parte_full/features/partes/model/parte_resumen_model.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

Future<void> generatePartePDF({
  required ParteResumen parte,
  required String? titulo,
}) async {
  final pdf = pw.Document();

  final now = DateTime.now();
  final formattedDate = DateFormat("d 'de' MMMM y", 'es_ES').format(now);

  final Uint8List imageBytes = await rootBundle
      .load('assets/logopdf.png')
      .then((data) => data.buffer.asUint8List());

  final image = pw.MemoryImage(imageBytes);

  final qrImage = await wrapQrToImageProvider(
    idParte: parte.parte.id.toString(),
    parteLlamador: parte.parte.llamador ?? 'Desconocido',
  );

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.letter,
      margin: pw.EdgeInsets.fromLTRB(
        2.0 * PdfPageFormat.cm,
        2.0 * PdfPageFormat.cm,
        2.0 * PdfPageFormat.cm,
        2.0 * PdfPageFormat.cm,
      ),
      build: (pw.Context context) {
        return [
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
                    titulo ?? 'TITULO DE DEPARTAMENTO',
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

              pw.Image(image, width: 60, height: 60),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Container(
                width: PdfPageFormat.letter.width - 100,
                child: pw.Text(
                  'PARTE DIARIO DEL ${titulo ?? 'TITULO DE DEPARTAMENTO'}',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    decoration: pw.TextDecoration.underline,
                    decorationColor: PdfColors.black,
                    decorationStyle: pw.TextDecorationStyle.solid,
                  ),
                  textAlign: pw.TextAlign.center,
                  maxLines: 3,
                  overflow: pw.TextOverflow.span,
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 20),

          for (final tabla in parte.tablas.entries.toList().reversed) ...[
            if (tabla.value.subtitulo != null)
              pw.Text(
                tabla.value.subtitulo!,
                style: pw.TextStyle(fontStyle: pw.FontStyle.italic),
              ),
            pw.SizedBox(height: 8),
            _buildPdfTable(tabla.value.datos),
            pw.SizedBox(height: 20),
          ],
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Text(
                'La Paz, $formattedDate',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Text(
                'DEMOSTRACIÓN:',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 8),

          for (final seccion in parte.detallesPersonal) ...[

            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 6),
              child: pw.Text(
                seccion.seccion.nombre,
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),

            for (final estado in seccion.estados) ...[
              pw.Text(
                estado.estado,
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 10.5,
                ),
              ),
              pw.SizedBox(height: 3),

              for (int i = 0; i < estado.personas.length; i++) ...[
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text(
                        '${i + 1}. ${estado.personas[i].nombreCompleto}',
                        style: const pw.TextStyle(fontSize: 10),
                        overflow: pw.TextOverflow.span,
                      ),
                    ),
                    pw.SizedBox(width: 8),
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text(
                        [
                          if ((estado.personas[i].fechaInicio ?? '').isNotEmpty)
                            'DESDE: ${_formatearFechaCorta(estado.personas[i].fechaInicio)}',
                          if ((estado.personas[i].fechaFin ?? '').isNotEmpty)
                            'HASTA: ${_formatearFechaCorta(estado.personas[i].fechaFin)}',
                        ].join('  |  '),
                        style: const pw.TextStyle(fontSize: 10),
                        textAlign: pw.TextAlign.right,
                        overflow: pw.TextOverflow.span,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 3),
              ],

              pw.SizedBox(height: 6),
            ],
          ],

          pw.SizedBox(height: 85),

          pw.Column(
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Text(
                    parte.parte.staffGeneral != null
                        ? '${parte.parte.staffGeneral}'
                        : 'NOMBRE DE COMANDANTE',
                    style: pw.TextStyle(fontSize: 9),
                  ),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Text(
                    'COMANDANTE ${titulo ?? 'TITULO DE DEPARTAMENTO'}',
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 5),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    parte.parte.staffGeneral != null
                        ? '${parte.parte.rubrica}'
                        : 'RUBRICA',
                  ),
                  pw.Image(qrImage, width: 80, height: 80),
                ],
              ),
            ],
          ),
        ];
      },
    ),
  );

  await Printing.layoutPdf(
    onLayout: (PdfPageFormat format) async => pdf.save(),
  );
}

String _formatearFechaCorta(String? fechaISO) {
  try {
    if (fechaISO == null || fechaISO.isEmpty) return '';
    final fecha = DateTime.parse(fechaISO);
    final formatoMes = DateFormat.MMM('es_ES');
    final mes = formatoMes.format(fecha).toUpperCase();
    final dia = fecha.day.toString().padLeft(2, '0');
    final anio = fecha.year.toString().substring(2);
    return '$dia-$mes-$anio';
  } catch (_) {
    return '';
  }
}

pw.Widget _buildPdfTable(List<TablaFila> filas) {
  if (filas.isEmpty) return pw.Container();

  final columnas = filas.first.valores.keys.where((k) => k != 'TOTAL').toList();

  return pw.Table(
    border: pw.TableBorder.all(),
    columnWidths: {
      0: const pw.FlexColumnWidth(2.5),
      for (int i = 1; i <= columnas.length; i++)
        i: const pw.FlexColumnWidth(1.5),
      columnas.length + 1: const pw.FlexColumnWidth(1.3),
    },
    children: [
      pw.TableRow(
        decoration: pw.BoxDecoration(color: PdfColors.grey200),
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.all(4),
            child: pw.Text(
              'DETALLE',
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
          ),
          for (final c in columnas)
            pw.Padding(
              padding: const pw.EdgeInsets.all(4),
              child: pw.Center(
                child: pw.Text(
                  c,
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ),
          pw.Padding(
            padding: const pw.EdgeInsets.all(4),
            child: pw.Text(
              'TOTAL',
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
      for (final fila in filas)
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(4),
              child: pw.Text(fila.detalle, style: pw.TextStyle(fontSize: 10)),
            ),
            for (final cat in columnas)
              pw.Padding(
                padding: const pw.EdgeInsets.all(4),
                child: pw.Center(
                  child: pw.Text(
                    fila.valores[cat].toString(),
                    style: pw.TextStyle(fontSize: 10),
                  ),
                ),
              ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(4),
              child: pw.Center(
                child: pw.Text(
                  fila.valores['TOTAL']?.toString() ?? '0',
                  style: pw.TextStyle(fontSize: 10),
                ),
              ),
            ),
          ],
        ),
    ],
  );
}

Future<pw.ImageProvider> wrapQrToImageProvider({
  required String idParte,
  required String parteLlamador,
}) async {
  final qrContent = json.encode({'nro': idParte, 'encargado': parteLlamador});

  final qrValidationResult = QrValidator.validate(
    data: qrContent,
    version: QrVersions.auto,
    errorCorrectionLevel: QrErrorCorrectLevel.M,
  );

  final qrCode = qrValidationResult.qrCode!;
  final painter = QrPainter.withQr(qr: qrCode, gapless: true);
  final image = await painter.toImageData(200);
  return pw.MemoryImage(image!.buffer.asUint8List());
}
