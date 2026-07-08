import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/complaint_submission_provider.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/glass_card.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/primary_button.dart';

class LocationForm extends ConsumerWidget {
  const LocationForm({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ComplaintSubmissionState state = ref.watch(complaintSubmissionProvider);
    final ComplaintSubmissionNotifier notifier =
        ref.read(complaintSubmissionProvider.notifier);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.location,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton.icon(
                onPressed: state.isLoadingLocation ? null : notifier.fetchLocation,
                icon: state.isLoadingLocation
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location_rounded),
                label: Text(l10n.fetchGps),
              ),
            ],
          ),
          if (state.locationError != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              state.locationError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 12),
          Text(l10n.manualCorrection, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 12),
          _LocationField(
            key: ValueKey<String>('address-${state.location.address}'),
            label: l10n.address,
            value: state.location.address,
            onChanged: (String value) => notifier.updateLocationField(address: value),
          ),
          _LocationField(
            key: ValueKey<String>('village-${state.location.village}'),
            label: l10n.village,
            value: state.location.village,
            onChanged: (String value) => notifier.updateLocationField(village: value),
          ),
          _LocationField(
            key: ValueKey<String>('district-${state.location.district}'),
            label: l10n.district,
            value: state.location.district,
            onChanged: (String value) => notifier.updateLocationField(district: value),
          ),
          _LocationField(
            key: ValueKey<String>('state-${state.location.state}'),
            label: l10n.state,
            value: state.location.state,
            onChanged: (String value) => notifier.updateLocationField(stateName: value),
          ),
          if (!state.hasFetchedLocation) ...<Widget>[
            const SizedBox(height: 16),
            PrimaryButton(
              label: l10n.fetchGps,
              icon: Icons.gps_fixed_rounded,
              onPressed: state.isLoadingLocation ? null : notifier.fetchLocation,
            ),
          ],
        ],
      ),
    );
  }
}

class _LocationField extends StatelessWidget {
  const _LocationField({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        onChanged: onChanged,
      ),
    );
  }
}
