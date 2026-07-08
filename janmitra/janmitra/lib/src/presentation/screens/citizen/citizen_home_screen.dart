import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:janmitra_ai/src/core/constants/supported_languages.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/citizen_dashboard_stats.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/citizen_providers.dart';
import 'package:janmitra_ai/src/presentation/providers/locale_provider.dart';
import 'package:janmitra_ai/src/presentation/providers/theme_provider.dart';
import 'package:janmitra_ai/src/presentation/screens/common/base_screen_scaffold.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/animated_section.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/material_stat_card.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/quick_action_card.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/recent_activity_tile.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/status_overview_card.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/welcome_banner.dart';
import 'package:janmitra_ai/src/core/utils/error_handler.dart';
import 'package:shimmer/shimmer.dart';

class CitizenHomeScreen extends ConsumerWidget {
  const CitizenHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final AsyncValue<CitizenDashboardStats> dashboardAsync =
        ref.watch(citizenDashboardProvider);
    final Locale currentLocale = ref.watch(localeProvider);

    return BaseScreenScaffold(
      title: l10n.citizenHomeTitle,
      actions: <Widget>[
        PopupMenuButton<String>(
          icon: const Icon(Icons.translate_rounded),
          onSelected: (String code) {
            ref.read(localeProvider.notifier).state = Locale(code);
          },
          itemBuilder: (BuildContext context) {
            return SupportedLanguages.all.entries
                .map(
                  (MapEntry<String, String> entry) => PopupMenuItem<String>(
                    value: entry.key,
                    child: Text(entry.value),
                  ),
                )
                .toList();
          },
        ),
        IconButton(
          icon: const Icon(Icons.brightness_6_rounded),
          onPressed: () {
            final ThemeMode current = ref.read(themeModeProvider);
            ref.read(themeModeProvider.notifier).state =
                current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
          },
        ),
      ],
      child: dashboardAsync.when(
        loading: () => _buildShimmerLoading(),
        error: (Object error, StackTrace _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
              const SizedBox(height: 16),
              Text(
                'Dashboard Unavailable',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(ErrorHandler.getFriendlyMessage(error), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => ref.invalidate(citizenDashboardProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (CitizenDashboardStats stats) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const AnimatedSection(child: WelcomeBanner()),
              const SizedBox(height: 20),
              AnimatedSection(
                delayMs: 80,
                child: MaterialStatCard(
                  label: l10n.totalSubmittedComplaints,
                  value: '${stats.totalSubmitted}',
                  icon: Icons.assignment_turned_in_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              AnimatedSection(
                delayMs: 140,
                child: StatusOverviewCard(
                  processingCount: stats.processingCount,
                  underReviewCount: stats.underReviewCount,
                  resolvedCount: stats.resolvedCount,
                ),
              ),
              const SizedBox(height: 24),
              AnimatedSection(
                delayMs: 200,
                child: Text(
                  l10n.recentActivity,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 12),
              AnimatedSection(
                delayMs: 240,
                child: stats.recentComplaints.isEmpty
                    ? const EmptyRecentActivity()
                    : Column(
                        children: stats.recentComplaints
                            .map(
                              (complaint) => RecentActivityTile(complaint: complaint),
                            )
                            .toList(),
                      ),
              ),
              const SizedBox(height: 24),
              AnimatedSection(
                delayMs: 300,
                child: Text(
                  l10n.quickActions,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 12),
              AnimatedSection(
                delayMs: 340,
                child: QuickActionCard(
                  label: l10n.submitComplaint,
                  subtitle: l10n.submitComplaintSubtitle,
                  icon: Icons.add_circle_outline_rounded,
                  onTap: () => context.go('/submit-issue'),
                ),
              ),
              const SizedBox(height: 12),
              AnimatedSection(
                delayMs: 380,
                child: QuickActionCard(
                  label: l10n.viewMpDashboard,
                  icon: Icons.query_stats_rounded,
                  onTap: () => context.go('/mp'),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${l10n.language}: ${SupportedLanguages.all[currentLocale.languageCode] ?? currentLocale.languageCode}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        children: [
          Container(height: 120, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16))),
          const SizedBox(height: 20),
          Container(height: 100, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16))),
          const SizedBox(height: 20),
          Container(height: 150, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16))),
        ],
      ),
    );
  }
}
