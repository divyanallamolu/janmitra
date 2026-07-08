import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint_status.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/complaint_status_label.dart';

class StatusOverviewCard extends StatelessWidget {
  const StatusOverviewCard({
    required this.processingCount,
    required this.underReviewCount,
    required this.resolvedCount,
    super.key,
  });

  final int processingCount;
  final int underReviewCount;
  final int resolvedCount;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.complaintStatus,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            _StatusRow(
              label: ComplaintStatusLabel.localized(
                context,
                ComplaintStatus.processing,
              ),
              count: processingCount,
              color: Theme.of(context).colorScheme.primary,
            ),
            _StatusRow(
              label: ComplaintStatusLabel.localized(
                context,
                ComplaintStatus.underReview,
              ),
              count: underReviewCount,
              color: Theme.of(context).colorScheme.tertiary,
            ),
            _StatusRow(
              label: ComplaintStatusLabel.localized(
                context,
                ComplaintStatus.resolved,
              ),
              count: resolvedCount,
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text(
            '$count',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
