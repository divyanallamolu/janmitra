import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';
import 'package:janmitra_ai/src/presentation/providers/mp/mp_providers.dart';
import 'package:janmitra_ai/src/presentation/screens/common/base_screen_scaffold.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/glass_card.dart';

class MpComplaintDetailsScreen extends ConsumerWidget {
  const MpComplaintDetailsScreen({super.key, required this.complaintId});

  final String complaintId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final complaintsAsync = ref.watch(mpComplaintsStreamProvider);

    return BaseScreenScaffold(
      title: 'Complaint Details',
      child: complaintsAsync.when(
        data: (complaints) {
          final complaint = complaints.firstWhere(
            (c) => c.id == complaintId,
            orElse: () => throw Exception('Complaint not found'),
          );
          return _buildDetails(context, complaint);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildDetails(BuildContext context, Complaint complaint) {
    final intel = complaint.intelligence;

    return ListView(
      children: [
        _buildPriorityCard(context, intel?.priorityScore ?? 0, intel?.priorityExplanation ?? 'No explanation available.'),
        const SizedBox(height: 16),
        _buildCitizenInfo(context, complaint),
        const SizedBox(height: 16),
        if (intel != null) _buildAiAnalysis(context, intel),
      ],
    );
  }

  Widget _buildPriorityCard(BuildContext context, int score, String explanation) {
    Color scoreColor = score >= 80 ? Colors.red : score >= 50 ? Colors.orange : Colors.green;

    return GlassCard(
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: scoreColor, width: 4)),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Priority Score',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: scoreColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    score.toString(),
                    style: TextStyle(color: scoreColor, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Why this score?', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(explanation, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildCitizenInfo(BuildContext context, Complaint complaint) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Original Submission', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const Divider(),
            if (complaint.description.isNotEmpty) ...[
              const Text('Description:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(complaint.description),
              const SizedBox(height: 8),
            ],
            if (complaint.hasVoiceInput && complaint.transcript.isNotEmpty) ...[
              const Text('Voice Transcript:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(complaint.transcript),
              const SizedBox(height: 8),
            ],
            Text('Language: ${complaint.languageCode}', style: const TextStyle(color: Colors.grey)),
            Text('Location: ${complaint.location.address}', style: const TextStyle(color: Colors.grey)),
            Text('Submitted: ${complaint.createdAt.toLocal().toString().split('.')[0]}', style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildAiAnalysis(BuildContext context, dynamic intel) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('AI Insights', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const Divider(),
            _buildDetailRow('Category', intel.category),
            _buildDetailRow('Severity', intel.severity),
            _buildDetailRow('Sentiment', intel.sentiment),
            if (intel.duplicateCluster.isNotEmpty)
              _buildDetailRow('Duplicate Cluster', intel.duplicateCluster),
            const SizedBox(height: 12),
            const Text('Translated Text:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(intel.translatedText),
            const SizedBox(height: 12),
            const Text('AI Summary:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(intel.summaryMedium),
            const SizedBox(height: 12),
            const Text('Recommendation:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(intel.recommendation, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
