import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/submission_type.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/complaint_status_label.dart';
import 'package:intl/intl.dart';

class RecentActivityTile extends StatelessWidget {
  const RecentActivityTile({required this.complaint, super.key});

  final Complaint complaint;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String formattedDate =
        DateFormat.yMMMd().add_jm().format(complaint.createdAt);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          child: Icon(
            _iconForType(complaint.submissionType),
            color: scheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          complaint.title.isNotEmpty ? complaint.title : complaint.description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(formattedDate),
        trailing: Chip(
          label: Text(
            ComplaintStatusLabel.localized(context, complaint.status),
            style: Theme.of(context).textTheme.labelSmall,
          ),
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }

  IconData _iconForType(SubmissionType type) {
    return switch (type) {
      SubmissionType.voice => Icons.mic_rounded,
      SubmissionType.image => Icons.image_rounded,
      SubmissionType.text => Icons.text_fields_rounded,
    };
  }
}

class EmptyRecentActivity extends StatelessWidget {
  const EmptyRecentActivity({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          l10n.noRecentActivity,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ),
    );
  }
}
