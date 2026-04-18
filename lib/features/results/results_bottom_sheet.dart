import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:provider/provider.dart';
import '../../models/scan_history.dart';
import '../../providers/history_provider.dart';
import '../../core/theme.dart';
import '../../models/diagnosis_result.dart';
import '../../providers/diagnosis_provider.dart';

class ResultsBottomSheet extends StatelessWidget {
  const ResultsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DiagnosisProvider>();
    final topResult = provider.topResult;

    if (topResult == null) return const SizedBox.shrink();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final historyProvider = context.read<HistoryProvider>();
    historyProvider.saveScan(ScanHistory(
      diseaseName: topResult.diseaseName,
      confidence: topResult.confidence,
      treatment: topResult.treatmentRecommendation,
      imagePath: provider.selectedImage?.path,
      scannedAt: DateTime.now(),
    ));
  });

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // --- Header ---
                Row(
                  children: [
                    const Icon(Icons.biotech_rounded,
                        color: AppTheme.primaryGreen),
                    const SizedBox(width: 8),
                    Text('Diagnosis Report',
                        style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: 24),

                // --- Main Result Card ---
                _MainResultCard(result: topResult),

                const SizedBox(height: 24),

                // --- Other Candidates (if any) ---
                if (provider.results.length > 1) ...[
                  Text('Other Possibilities',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  ...provider.results
                      .skip(1)
                      .map((r) => _CandidateRow(result: r)),
                  const SizedBox(height: 24),
                ],

                // --- Treatment Recommendation ---
                _TreatmentCard(result: topResult),

                const SizedBox(height: 24),

                // --- Disclaimer ---
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.warningAmber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppTheme.warningAmber.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          color: AppTheme.warningAmber, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'AI results are indicative only. Always consult an agronomist for critical decisions.',
                          style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.warningAmber.withOpacity(0.9)),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // --- Scan Again Button ---
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Scan Another Plant'),
                  style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// Main result card with confidence ring
// ─────────────────────────────────────────────
class _MainResultCard extends StatelessWidget {
  final DiagnosisResult result;
  const _MainResultCard({required this.result});

  Color get _severityColor {
    return switch (result.severity) {
      DiagnosisSeverity.none => AppTheme.successGreen,
      DiagnosisSeverity.low => AppTheme.lightGreen,
      DiagnosisSeverity.medium => AppTheme.warningAmber,
      DiagnosisSeverity.high => AppTheme.errorRed,
    };
  }

  String get _severityLabel {
    return switch (result.severity) {
      DiagnosisSeverity.none => 'Healthy',
      DiagnosisSeverity.low => 'Low Risk',
      DiagnosisSeverity.medium => 'Moderate Risk',
      DiagnosisSeverity.high => 'High Risk',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _severityColor.withOpacity(0.08),
            _severityColor.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: _severityColor.withOpacity(0.25), width: 1.5),
      ),
      child: Row(
        children: [
          // Confidence Ring
          CircularPercentIndicator(
            radius: 52,
            lineWidth: 8,
            percent: result.confidence.clamp(0.0, 1.0),
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  result.confidencePercent,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _severityColor),
                ),
                Text('conf.',
                    style: const TextStyle(
                        fontSize: 10, color: AppTheme.textSecondary)),
              ],
            ),
            progressColor: _severityColor,
            backgroundColor: _severityColor.withOpacity(0.15),
            circularStrokeCap: CircularStrokeCap.round,
            animation: true,
          ),

          const SizedBox(width: 20),

          // Disease Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _severityColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _severityLabel,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _severityColor,
                        letterSpacing: 0.5),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  result.diseaseName,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontSize: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Secondary candidate result row
// ─────────────────────────────────────────────
class _CandidateRow extends StatelessWidget {
  final DiagnosisResult result;
  const _CandidateRow({required this.result});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.arrow_right_rounded,
              color: AppTheme.textSecondary, size: 20),
          const SizedBox(width: 6),
          Expanded(
            child: Text(result.diseaseName,
                style: Theme.of(context).textTheme.bodyLarge),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.accentGreen.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              result.confidencePercent,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryGreen),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Treatment recommendation card
// ─────────────────────────────────────────────
class _TreatmentCard extends StatelessWidget {
  final DiagnosisResult result;
  const _TreatmentCard({required this.result});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.medical_services_rounded,
                color: AppTheme.primaryGreen, size: 20),
            const SizedBox(width: 8),
            Text('Treatment Recommendation',
                style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.backgroundLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: AppTheme.accentGreen.withOpacity(0.4), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TODO: Replace this placeholder with a real API or DB lookup
              // for richer, structured treatment steps.
              Text(
                result.treatmentRecommendation,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(height: 1.6),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () {
                  // TODO: Navigate to a detailed treatment guide page
                  // or open an external resource URL
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Full treatment guide — coming soon!'),
                      backgroundColor: AppTheme.primaryGreen,
                    ),
                  );
                },
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('Full Treatment Guide'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryGreen,
                  side: const BorderSide(color: AppTheme.primaryGreen),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}