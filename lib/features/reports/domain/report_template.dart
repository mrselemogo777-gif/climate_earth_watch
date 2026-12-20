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
    int? fireCount,
    double? fireCo2,
  }) async {
    final pdf = pw.Document();
    final isHistorical = prediction.year < 2025;
    final resilienceScore = _calculateResilienceScore(prediction.tier.name, ndviViq ?? 100.0, solarKw: isHistorical ? 0.0 : (solarKw ?? 0.0));
    final resilienceExplanation = _resilienceExplanation(int.parse(resilienceScore));

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // HEADER
              pw.Text('BOTSWANA CLIMATE EARTH WATCH', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey900)),
              pw.SizedBox(height: 2),
              pw.Text('Water-Energy-Food Nexus Decision Support', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
              pw.Text('Decision-support only. Human review required before action.', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500, fontStyle: pw.FontStyle.italic)),
              pw.Divider(thickness: 1, color: PdfColors.blueGrey900),
              pw.SizedBox(height: 12),

              // DISTRICT & SCORE
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(prediction.districtName.toUpperCase(), style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey900)),
                      pw.SizedBox(height: 2),
                      pw.Text('${prediction.dekadDate} · Generated ${DateTime.now().toString().split('.')[0]}', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                    ],
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: pw.BoxDecoration(
                      color: _tierBg(prediction),
                      border: pw.Border.all(color: _tierFg(prediction)),
                      borderRadius: pw.BorderRadius.circular(6),
                    ),
                    child: pw.Column(
                      children: [
                        pw.Text('${(prediction.probability * 100).toStringAsFixed(1)}%', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: _tierFg(prediction))),
                        pw.Text('DROUGHT PROBABILITY', style: pw.TextStyle(fontSize: 7, color: _tierFg(prediction), fontWeight: pw.FontWeight.bold)),
                        pw.Text(prediction.tier.name.toUpperCase(), style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: _tierFg(prediction))),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 12),

              // PRIMARY SIGNAL
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300), borderRadius: pw.BorderRadius.circular(6)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('PRIMARY SIGNAL', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.grey600)),
                    pw.SizedBox(height: 4),
                    pw.Text(prediction.primarySignalSentence, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 2),
                    pw.Text('Operating Point: $operatingPoint (Threshold: ${prediction.thresholdUsed})', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),

              // LIVE FIRE THREAT (Current Only)
              if (!isHistorical && fireCount != null && fireCount > 0) ...[
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.red50,
                    borderRadius: pw.BorderRadius.circular(6),
                    border: pw.Border.all(color: PdfColors.red200),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('LIVE VELD FIRE THREAT', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.red900)),
                          pw.SizedBox(height: 2),
                          pw.Text('$fireCount active thermal anomalies detected', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text('${fireCo2?.toStringAsFixed(0) ?? "0"}t', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.red900)),
                          pw.Text('CO₂ released', style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey600)),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 10),
              ],

              // HEAT STRESS & ENERGY IN ROW
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (thI != null)
                    pw.Expanded(
                      child: pw.Container(
                        padding: const pw.EdgeInsets.all(10),
                        decoration: pw.BoxDecoration(
                          color: thI >= 79 ? PdfColors.red50 : PdfColors.green50,
                          borderRadius: pw.BorderRadius.circular(6),
                          border: pw.Border.all(color: thI >= 79 ? PdfColors.red200 : PdfColors.green200),
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('HEAT STRESS (THI)', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: thI >= 79 ? PdfColors.red900 : PdfColors.green900)),
                            pw.SizedBox(height: 4),
                            pw.Text('${thI.toStringAsFixed(1)}', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: thI >= 79 ? PdfColors.red900 : PdfColors.green900)),
                          ],
                        ),
                      ),
                    ),
                  pw.SizedBox(width: 10),
                  if (solarKw != null && solarKw > 0)
                    pw.Expanded(
                      child: pw.Container(
                        padding: const pw.EdgeInsets.all(10),
                        decoration: pw.BoxDecoration(color: PdfColors.green50, borderRadius: pw.BorderRadius.circular(6)),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('SOLAR ARRAY', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
                            pw.SizedBox(height: 4),
                            pw.Text('${solarKw.toStringAsFixed(2)} kW', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
                            pw.Text('P ${(annualSavingsBwp ?? 0).toStringAsFixed(0)} saved/year', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              pw.SizedBox(height: 10),

              // IPCC RESILIENCE INDEX
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.green800), borderRadius: pw.BorderRadius.circular(6)),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('IPCC-ALIGNED CLIMATE RESILIENCE INDEX', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11, color: PdfColors.green900)),
                          pw.SizedBox(height: 4),
                          pw.Text(isHistorical ? 'Historical analysis (no solar adaptive capacity applied). $resilienceExplanation' : resilienceExplanation, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
                          pw.SizedBox(height: 2),
                          pw.Text('0-49: High Vulnerability | 50-74: Moderate | 75-100: High Resilience', style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey500)),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 16),
                    pw.Text('$resilienceScore / 100', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 22, color: PdfColors.green800)),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),

              // COMPACT FEATURES GRID
              pw.Text('MODEL INPUT FEATURES (31)', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey900)),
              pw.SizedBox(height: 4),
              pw.Wrap(
                spacing: 8,
                runSpacing: 4,
                children: prediction.features.map((f) => 
                  pw.Container(
                    width: 150,
                    padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(f.name, style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey800)),
                        pw.Text(f.value.toStringAsFixed(2), style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey600)),
                      ],
                    ),
                  ),
                ).toList(),
              ),
              pw.Spacer(),

              // SIGN-OFF (Compact)
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400), borderRadius: pw.BorderRadius.circular(6)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('SUPERVISOR VERIFICATION', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.Text('Requires sign-off from a qualified District Agricultural Officer.', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
                    pw.SizedBox(height: 8),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Verified by: _______________', style: const pw.TextStyle(fontSize: 8)),
                        pw.Text('Signature: _______________', style: const pw.TextStyle(fontSize: 8)),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Title: _______________', style: const pw.TextStyle(fontSize: 8)),
                        pw.Text('Date: _______________', style: const pw.TextStyle(fontSize: 8)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'EarthWatch_${prediction.districtName}_${prediction.dekadDate}.pdf',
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
    int exposureScore = 100;
    if (tier.toUpperCase() == 'HIGH') exposureScore = 20;
    if (tier.toUpperCase() == 'ELEVATED') exposureScore = 50;
    int sensitivityScore = (ndvi.clamp(50.0, 150.0) / 150.0 * 100).toInt();
    int adaptiveScore = ((solarKw / 5.0).clamp(0.0, 1.0) * 100).toInt();
    int finalScore = ((exposureScore * 0.4) + (sensitivityScore * 0.4) + (adaptiveScore * 0.2)).round();
    return finalScore.clamp(0, 100).toString();
  }

  static String _resilienceExplanation(int score) {
    if (score < 50) {
      return 'HIGH VULNERABILITY. This farm is highly exposed to drought, has poor pasture health, and limited adaptive capacity. Urgent intervention recommended.';
    } else if (score < 75) {
      return 'MODERATE RESILIENCE. This farm has some drought exposure, some pasture health, and some adaptive capacity (solar), but is not fully protected.';
    } else {
      return 'HIGH RESILIENCE. This farm has strong pasture health, low drought exposure, and high adaptive capacity (solar), making it a low-risk investment.';
    }
  }
}
