import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/ai_processing_step.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/ai_step_label.dart';

class AiStepTile extends StatelessWidget {
  const AiStepTile({
    required this.step,
    required this.index,
    super.key,
  });

  final AiProcessingStep step;
  final int index;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String label = AiStepLabel.localized(context, step.type);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + (index * 80)),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(24 * (1 - value), 0),
            child: child,
          ),
        );
      },
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        color: _backgroundColor(scheme),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ListTile(
          leading: _buildLeading(scheme),
          title: Text(label),
          subtitle: Text(_statusLabel(l10n)),
          trailing: _buildTrailing(scheme),
        ),
      ),
    );
  }

  Color _backgroundColor(ColorScheme scheme) {
    return switch (step.status) {
      AiStepStatus.active => scheme.primaryContainer.withValues(alpha: 0.45),
      AiStepStatus.completed => scheme.tertiaryContainer.withValues(alpha: 0.35),
      AiStepStatus.failed => scheme.errorContainer.withValues(alpha: 0.35),
      AiStepStatus.pending => scheme.surfaceContainerHighest.withValues(alpha: 0.35),
    };
  }

  Widget _buildLeading(ColorScheme scheme) {
    return switch (step.status) {
      AiStepStatus.completed => CircleAvatar(
          backgroundColor: Colors.green.withValues(alpha: 0.15),
          child: const Icon(Icons.check_rounded, color: Colors.green),
        ),
      AiStepStatus.active => SizedBox(
          width: 40,
          height: 40,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: scheme.primary,
          ),
        ),
      AiStepStatus.failed => CircleAvatar(
          backgroundColor: scheme.errorContainer,
          child: Icon(Icons.error_outline_rounded, color: scheme.error),
        ),
      AiStepStatus.pending => CircleAvatar(
          backgroundColor: scheme.surfaceContainerHighest,
          child: Icon(Icons.hourglass_empty_rounded, color: scheme.outline),
        ),
    };
  }

  Widget? _buildTrailing(ColorScheme scheme) {
    if (step.status != AiStepStatus.active) {
      return null;
    }

    return Icon(Icons.auto_awesome_rounded, color: scheme.primary);
  }

  String _statusLabel(AppLocalizations l10n) {
    return switch (step.status) {
      AiStepStatus.pending => l10n.stepPending,
      AiStepStatus.active => l10n.stepActive,
      AiStepStatus.completed => l10n.stepCompleted,
      AiStepStatus.failed => l10n.stepFailed,
    };
  }
}
