import 'dart:io';

import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/complaint_submission_provider.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/glass_card.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/primary_button.dart';

class ImagePickerPanel extends ConsumerWidget {
  const ImagePickerPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ComplaintSubmissionState state = ref.watch(complaintSubmissionProvider);
    final ComplaintSubmissionNotifier notifier =
        ref.read(complaintSubmissionProvider.notifier);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (state.imagePath == null) ...<Widget>[
            PrimaryButton(
              label: l10n.pickFromGallery,
              icon: Icons.photo_library_rounded,
              onPressed: notifier.pickFromGallery,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: notifier.captureFromCamera,
              icon: const Icon(Icons.photo_camera_rounded),
              label: Text(l10n.takePhoto),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ] else ...<Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.file(
                  File(state.imagePath!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: notifier.captureFromCamera,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(l10n.retakePhoto),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextButton.icon(
                    onPressed: notifier.removeImage,
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: Text(l10n.removeImage),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
