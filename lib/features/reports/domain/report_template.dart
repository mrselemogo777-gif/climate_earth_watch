import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../core/models/prediction.dart';

class ReportTemplate {
  static Future<void> generateAndShare({
    required Prediction prediction,
    required String operatingPoint,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        header: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('BOTSWANA CLIMATE EARTH WATCH', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              pw.Text('Satellite-Driven Drought Decision Support', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
              pw.SizedBox(height: 8),
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  color: PdfColors.red50,
                  border: pw.Border.all(color: PdfColors.red200),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Text('DECISION-SUPPORT ONLY. Human review required before action. Not designed for autonomous aid triggering.',
                  style: pw.TextStyle(fontSize: 9, color: PdfColors.red900, fontWeight: pw.FontWeight.bold)),
              ),
              pw.Divider(thickness: 2, color: PdfColors.blueGrey900),
            ],
          );
        },
        footer: (context) {
          return pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Model: Pula Watch v5 (RF + XGBoost) | Data: CHIRPS v2, NOAA ONI', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
              pw.Text('Page ${context.pageNumber} of ${context.pagesCount}', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
            ],
          );
        },
        build: (context) => [
          pw.SizedBox(height: 20),
          
          // DISTRICT & DATE HEADER
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(prediction.districtName.toUpperCase(), style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey900)),
                  pw.SizedBox(height: 4),
                  pw.Text('${prediction.year} · Dekad ${prediction.dekad} · Generated ${DateTime.now().toString().split('.')[0]}', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                ],
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: pw.BoxDecoration(
                  color: _tierBg(prediction),
                  border: pw.Border.all(color: _tierFg(prediction)),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  children: [
                    pw.Text('${(prediction.probability * 100).toStringAsFixed(1)}%', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: _tierFg(prediction))),
                    pw.Text('DROUGHT PROBABILITY', style: pw.TextStyle(fontSize: 8, color: _tierFg(prediction))),
                    pw.SizedBox(height: 2),
                    pw.Text(prediction.tier.name.toUpperCase(), style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _tierFg(prediction))),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 24),

          // PRIMARY SIGNAL
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300), borderRadius: pw.BorderRadius.circular(8)),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('PRIMARY SIGNAL', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey600)),
                pw.SizedBox(height: 6),
                pw.Text(prediction.primarySignalSentence, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 4),
                pw.Text('Operating Point: $operatingPoint (Threshold: ${prediction.thresholdUsed})', style: const pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 4),
                pw.Text('ENSO ONI: ${prediction.ensoOni.toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
          ),
          pw.SizedBox(height: 24),

          // 31 FEATURES TABLE
          pw.Text('MODEL INPUT FEATURES (31)', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: ['Feature', 'Category', 'Value', 'Primary'],
            data: prediction.features.map((f) => [
              f.name,
              f.group,
              f.value.toStringAsFixed(4),
              f.isPrimary ? '★ YES' : '—',
            ]).toList(),
            headerStyle: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            cellAlignment: pw.Alignment.centerLeft,
            columnWidths: {
              0: const pw.FlexColumnWidth(3),
              1: const pw.FlexColumnWidth(3),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FlexColumnWidth(1.5),
            },
          ),
          pw.SizedBox(height: 24),

          // SIGN-OFF BLOCK (RBAC PLACEHOLDER FOR NOW)
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400), borderRadius: pw.BorderRadius.circular(8)),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('SUPERVISOR VERIFICATION', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                pw.Text('This report requires sign-off from a qualified District Agricultural Officer before any operational action is taken.', style: const pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 16),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                      pw.Text('Verified by: _________________________', style: const pw.TextStyle(fontSize: 10)),
                      pw.SizedBox(height: 4),
                      pw.Text('Title: _________________________', style: const pw.TextStyle(fontSize: 10)),
                    ]),
                    pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                      pw.Text('Signature: _________________________', style: const pw.TextStyle(fontSize: 10)),
                      pw.SizedBox(height: 4),
                      pw.Text('Date: _________________________', style: const pw.TextStyle(fontSize: 10)),
                    ]),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'EarthWatch_${prediction.districtName}_${prediction.year}_D${prediction.dekad}.pdf',
    );
  }

  static PdfColor _tierBg(Prediction p) {
    if (p.probability >= 0.8) return PdfColors.red100;
    if (p.probability >= 0.65) return PdfColors.orange100;
    return PdfColors.green100;
  }

  static PdfColor _tierFg(Prediction p) {
    if (p.probability >= 0.8) return PdfColors.red900;
    if (p.probability >= 0.65) return PdfColors.orange900;
    return PdfColors.green900;
  }


  String _calculateResilienceScore(Map<String, dynamic> prediction) {
    // Logic: Higher drought risk = lower resilience score
    final tier = (prediction['tier'] ?? 'LOW').toString().toUpperCase();
    final ndvi = (prediction['ndvi_viq'] as num?)?.toDouble() ?? 100.0;
    
    int score = 85; // Base score
    
    if (tier == 'HIGH') score -= 40;
    if (tier == 'ELEVATED') score -= 20;
    
    if (ndvi < 80) score -= 15;
    if (ndvi < 50) score -= 20;
    
    return score.clamp(0, 100).toString();
  }

}