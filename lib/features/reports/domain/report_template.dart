import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../core/models/prediction.dart';

class ReportTemplate {
  static Future<void> generateAndShare({
    required Prediction prediction,
    required String operatingPoint,
    double? thI,
    double? solarKw,
    double? annualSavingsBwp,
    double? co2AvoidedTonnes,
    double? ndviViq,
  }) async {
    final pdf = pw.Document();
    final resilienceScore = _calculateResilienceScore(prediction.tier.name, ndviViq ?? 100.0, solarKw: solarKw ?? 0.0);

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
              pw.Text('Water-Energy-Food Nexus Decision Support', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
              pw.SizedBox(height: 8),
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  color: PdfColors.red50,
                  border: pw.Border.all(color: PdfColors.red200),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Text('DECISION-SUPPORT ONLY. Human review required before action.',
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
              pw.Text('Model: Pula Watch v5 | Data: CHIRPS v2, NASA POWER, NOAA ONI', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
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
              ],
            ),
          ),
          pw.SizedBox(height: 24),

          // HEAT STRESS (THI)
          if (thI != null) ...[
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(color: thI >= 79 ? PdfColors.red50 : PdfColors.green50, borderRadius: pw.BorderRadius.circular(8)),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('HEAT STRESS (THI)', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: thI >= 79 ? PdfColors.red900 : PdfColors.green900)),
                      pw.SizedBox(height: 4),
                      pw.Text('Temperature-Humidity Index for Livestock', style: const pw.TextStyle(fontSize: 9)),
                    ],
                  ),
                  pw.Text('${thI.toStringAsFixed(1)}', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: thI >= 79 ? PdfColors.red900 : PdfColors.green900)),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
          ],

          // SOLAR BOREHOLE SIZING
          if (solarKw != null) ...[
            pw.Text('GREEN ENERGY ASSESSMENT', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: ['Metric', 'Value'],
              data: [
                ['Recommended Solar Array', '${solarKw.toStringAsFixed(2)} kW'],
                ['Estimated Annual Savings', 'P ${(annualSavingsBwp ?? 0).toStringAsFixed(0)}'],
                ['CO₂ Avoided (IPCC Tier-1)', '${(co2AvoidedTonnes ?? 0).toStringAsFixed(2)} tonnes/year'],
              ],
              headerStyle: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
              cellStyle: const pw.TextStyle(fontSize: 9),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.green100),
            ),
            pw.SizedBox(height: 16),
          ],

          // CLIMATE RESILIENCE SCORE
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.green800),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('IPCC-ALIGNED RESILIENCE INDEX', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                    pw.SizedBox(height: 2),
                    pw.Text('0-49: High Vulnerability | 50-74: Moderate | 75-100: High Resilience', style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey600)),
                    pw.Text('(40% Drought Exposure, 40% NDVI Sensitivity, 20% Solar Capacity)', style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey600)),
                  ],
                ),
                pw.Text('$resilienceScore / 100', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18, color: PdfColors.green800)),
              ],
            ),
          ),
          pw.SizedBox(height: 24),

          // FEATURES TABLE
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
          ),
          pw.SizedBox(height: 24),

          // SIGN-OFF
          pw.Wrap(
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400), borderRadius: pw.BorderRadius.circular(8)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('SUPERVISOR VERIFICATION', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                pw.Text('This report requires sign-off from a qualified District Agricultural Officer.', style: const pw.TextStyle(fontSize: 10)),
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

  static String _calculateResilienceScore(String tier, double ndvi, {double solarKw = 0.0}) {
    // IPCC-Aligned Resilience Index (0 = Highly Vulnerable, 100 = Highly Resilient)
    int exposureScore = 100;
    if (tier.toUpperCase() == 'HIGH') exposureScore = 20;
    if (tier.toUpperCase() == 'ELEVATED') exposureScore = 50;
    int sensitivityScore = (ndvi.clamp(50.0, 150.0) / 150.0 * 100).toInt();
    int adaptiveScore = ((solarKw / 5.0).clamp(0.0, 1.0) * 100).toInt();
    int finalScore = ((exposureScore * 0.4) + (sensitivityScore * 0.4) + (adaptiveScore * 0.2)).round();
    return finalScore.clamp(0, 100).toString();
  }
}
