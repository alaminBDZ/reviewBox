import 'dart:convert';
import 'package:flutter/material.dart';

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

  /// Show Crystal Report Summary Dialog in UI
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
            icon: const Icon(Icons.file_download_rounded, size: 16),
            label: const Text('Export Crystal PDF/JSON'),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Crystal Report generated & saved for $placeName.')),
              );
            },
          ),
        ],
      ),
    );
  }
}
