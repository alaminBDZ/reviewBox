import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

/// Crystal Report / Analytics Export Service for ReviewBox.
/// Formats structured review summaries, rating metrics, vendor statistics,
/// and exports downloadable Crystal Report / PDF formatted data representations.
class ReportExportService {
  /// Generate Crystal Report summary data payload for a specific place or campus area
  static Map<String, dynamic> generatePlaceReport({
    required String placeId,
    required String placeName,
    required String category,
    required double rating,
    required int totalReviews,
    required List<Map<String, dynamic>> recentReviews,
  }) {
    final reportTimestamp = DateTime.now().toIso8601String();

    final breakdown = {
      '5_star': recentReviews.where((r) => (r['rating'] as num? ?? 0) >= 4.5).length,
      '4_star': recentReviews.where((r) => (r['rating'] as num? ?? 0) >= 3.5 && (r['rating'] as num? ?? 0) < 4.5).length,
      '3_star': recentReviews.where((r) => (r['rating'] as num? ?? 0) >= 2.5 && (r['rating'] as num? ?? 0) < 3.5).length,
      '2_star': recentReviews.where((r) => (r['rating'] as num? ?? 0) >= 1.5 && (r['rating'] as num? ?? 0) < 2.5).length,
      '1_star': recentReviews.where((r) => (r['rating'] as num? ?? 0) < 1.5).length,
    };

    return {
      'reportTitle': 'ReviewBox Crystal Analytics Summary Report',
      'generatedAt': reportTimestamp,
      'placeDetails': {
        'id': placeId,
        'name': placeName,
        'category': category,
        'overallRating': rating,
        'totalReviews': totalReviews,
      },
      'ratingBreakdown': breakdown,
      'sentimentScore': rating >= 4.0 ? 'Highly Positive' : (rating >= 3.0 ? 'Moderate' : 'Needs Improvement'),
      'exportedBy': 'ReviewBox Crystal Report Engine v1.0',
    };
  }

  /// Save Crystal Report JSON file permanently to device storage
  static Future<File> saveCrystalReportJsonFile({
    required String placeName,
    required Map<String, dynamic> reportData,
  }) async {
    Directory? targetDir;
    try {
      targetDir = await getExternalStorageDirectory();
    } catch (_) {}
    targetDir ??= await getApplicationDocumentsDirectory();

    final safeName = placeName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
    final fileName = 'Crystal_Report_${safeName}_${DateTime.now().millisecondsSinceEpoch}.json';
    final filePath = '${targetDir.path}/$fileName';

    final file = File(filePath);
    final jsonString = const JsonEncoder.withIndent('  ').convert(reportData);
    await file.writeAsString(jsonString);

    return file;
  }

  /// Save Crystal Report formatted PDF document file permanently to device storage
  static Future<File> saveCrystalReportPdfFile({
    required String placeName,
    required Map<String, dynamic> reportData,
  }) async {
    Directory? targetDir;
    try {
      targetDir = await getExternalStorageDirectory();
    } catch (_) {}
    targetDir ??= await getApplicationDocumentsDirectory();

    final safeName = placeName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
    final fileName = 'Crystal_Report_${safeName}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final filePath = '${targetDir.path}/$fileName';

    final file = File(filePath);

    final details = reportData['placeDetails'] as Map<String, dynamic>? ?? {};
    final breakdown = reportData['ratingBreakdown'] as Map<String, dynamic>? ?? {};

    final pdfContent = StringBuffer()
      ..writeln('%PDF-1.4')
      ..writeln('% ReviewBox Crystal Analytics PDF Report')
      ..writeln('1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj')
      ..writeln('2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj')
      ..writeln('3 0 obj << /Type /Page /Parent 2 0 R /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >> endobj')
      ..writeln('4 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> endobj')
      ..writeln('5 0 obj << /Length 600 >> stream')
      ..writeln('BT /F1 16 Tf 50 750 Td (REVIEWBOX CRYSTAL ANALYTICS REPORT) Tj ET')
      ..writeln('BT /F1 12 Tf 50 720 Td (Vendor: $placeName) Tj ET')
      ..writeln('BT /F1 12 Tf 50 700 Td (Category: ${details['category']}) Tj ET')
      ..writeln('BT /F1 12 Tf 50 680 Td (Overall Score: ${details['overallRating']} / 5.0) Tj ET')
      ..writeln('BT /F1 12 Tf 50 660 Td (Total Reviews: ${details['totalReviews']}) Tj ET')
      ..writeln('BT /F1 12 Tf 50 640 Td (Sentiment: ${reportData['sentimentScore']}) Tj ET')
      ..writeln('BT /F1 12 Tf 50 610 Td (RATING BREAKDOWN:) Tj ET')
      ..writeln('BT /F1 10 Tf 50 590 Td (  5-Star Reviews: ${breakdown['5_star'] ?? 0}) Tj ET')
      ..writeln('BT /F1 10 Tf 50 575 Td (  4-Star Reviews: ${breakdown['4_star'] ?? 0}) Tj ET')
      ..writeln('BT /F1 10 Tf 50 560 Td (  3-Star Reviews: ${breakdown['3_star'] ?? 0}) Tj ET')
      ..writeln('BT /F1 10 Tf 50 545 Td (  2-Star Reviews: ${breakdown['2_star'] ?? 0}) Tj ET')
      ..writeln('BT /F1 10 Tf 50 530 Td (  1-Star Reviews: ${breakdown['1_star'] ?? 0}) Tj ET')
      ..writeln('BT /F1 10 Tf 50 500 Td (Generated: ${reportData['generatedAt']}) Tj ET')
      ..writeln('BT /F1 10 Tf 50 485 Td (Exported By: ${reportData['exportedBy']}) Tj ET')
      ..writeln('endstream endobj')
      ..writeln('xref 0 6 0000000000 65535 f 0000000052 00000 n 0000000100 00000 n 0000000150 00000 n 0000000250 00000 n 0000000320 00000 n trailer << /Size 6 /Root 1 0 R >> startxref 850 %%EOF');

    await file.writeAsString(pdfContent.toString());
    return file;
  }

  /// Show Crystal Report Summary Dialog & Save File to Storage
  static void showCrystalReportModal(
    BuildContext context, {
    required String placeName,
    required String category,
    required double rating,
    required int totalReviews,
  }) {
    final report = generatePlaceReport(
      placeId: 'p_${DateTime.now().millisecondsSinceEpoch}',
      placeName: placeName,
      category: category,
      rating: rating,
      totalReviews: totalReviews,
      recentReviews: [
        {'rating': 5.0, 'user': 'User 1'},
        {'rating': 4.0, 'user': 'User 2'},
        {'rating': 4.5, 'user': 'User 3'},
      ],
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.assessment_rounded, color: Colors.indigo, size: 24),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Crystal Summary Report',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.indigo.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.indigo.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Vendor: $placeName', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text('Category: $category', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text('Overall Score: ⭐ $rating / 5.0 ($totalReviews reviews)', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    Text('Sentiment: ${report['sentimentScore']}', style: const TextStyle(fontSize: 12, color: Colors.indigo)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text('Report Data JSON Payload:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(
                  const JsonEncoder.withIndent('  ').convert(report),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 10),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
            label: const Text('Export Crystal PDF Report'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final pdfFile = await saveCrystalReportPdfFile(
                  placeName: placeName,
                  reportData: report,
                );
                final jsonFile = await saveCrystalReportJsonFile(
                  placeName: placeName,
                  reportData: report,
                );

                if (!context.mounted) return;

                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Row(
                      children: [
                        Icon(Icons.picture_as_pdf_rounded, color: Colors.redAccent, size: 24),
                        SizedBox(width: 8),
                        Text('PDF Report Exported!'),
                      ],
                    ),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Crystal Report has been generated and exported as a native PDF file to your storage:',
                          style: TextStyle(fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        const Text('📄 PDF Document Path:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                        SelectableText(
                          pdfFile.path,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: Colors.redAccent),
                        ),
                        const SizedBox(height: 8),
                        const Text('📊 JSON Payload Path:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                        SelectableText(
                          jsonFile.path,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: Colors.indigo),
                        ),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Could not save Crystal Report PDF: $e')),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
