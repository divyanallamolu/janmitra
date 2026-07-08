import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/presentation/providers/dataset_providers.dart';
import 'package:janmitra_ai/src/presentation/screens/common/base_screen_scaffold.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/glass_card.dart';
import 'package:janmitra_ai/src/core/utils/error_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:shimmer/shimmer.dart';

class MpHomeView extends ConsumerWidget {
  const MpHomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);

    return BaseScreenScaffold(
      title: 'Constituency Dashboard',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildWelcomeBanner(context),
          const SizedBox(height: 16),
          _buildActionButtons(context, ref),
          const SizedBox(height: 16),
          Expanded(
            child: statsAsync.when(
              data: (stats) => AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: ListView(
                  key: const ValueKey('content'),
                  children: [
                    _buildStatsGrid(context, stats),
                    const SizedBox(height: 24),
                    Text(
                      'Live Activity Feed (Dataset)',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    _buildLiveFeed(context, stats.recentComplaints),
                  ],
                ),
              ),
              loading: () => _buildShimmerLoading(context),
              error: (err, _) => _buildErrorState(context, ref, err),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerLoading(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView(
        children: [
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.5,
            children: List.generate(4, (index) => const GlassCard(child: SizedBox())),
          ),
          const SizedBox(height: 24),
          Container(width: 200, height: 24, color: Colors.white),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 5,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, __) => GlassCard(
              child: ListTile(
                leading: const CircleAvatar(),
                title: Container(height: 16, color: Colors.white),
                subtitle: Container(height: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref, Object err) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
          const SizedBox(height: 16),
          Text(
            'Failed to load dashboard data',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(ErrorHandler.getFriendlyMessage(err), style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => ref.invalidate(dashboardStatsProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeBanner(BuildContext context) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Welcome, Hon\'ble MP',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Real-time AI analysis of citizen issues across your constituency using integrated datasets.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () async {
              try {
                final useCase = ref.read(generateReportUseCaseProvider);
                await useCase.generateAndPrintReport();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error generating report: $e')));
                }
              }
            },
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('AI Report'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _exportCsv(context, ref),
            icon: const Icon(Icons.download),
            label: const Text('CSV Export'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _showSmartSearch(context, ref),
            icon: const Icon(Icons.search),
            label: const Text('Search'),
          ),
        ),
      ],
    );
  }

  Future<void> _exportCsv(BuildContext context, WidgetRef ref) async {
    try {
      final repo = ref.read(datasetRepositoryProvider);
      final complaints = await repo.getComplaints();
      
      List<List<dynamic>> rows = [
        ['ID', 'Category', 'Severity', 'AI Priority Score', 'Status', 'Recommended Project']
      ];
      
      for (var c in complaints) {
        rows.add([
          c.complaintId, c.category, c.severity, c.aiPriorityScore, c.status, c.recommendedProject
        ]);
      }
      
      String csvData = Csv().encode(rows);
      
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/complaints_export.csv';
      final file = File(path);
      await file.writeAsString(csvData);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('CSV Exported Successfully!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to export CSV: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showSmartSearch(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const SmartSearchWidget(),
    );
  }

  Widget _buildStatsGrid(BuildContext context, DashboardStats stats) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.5,
      children: <Widget>[
        _StatCard(title: 'Total Issues', value: '${stats.totalComplaints}', icon: Icons.warning_amber),
        _StatCard(title: 'Resolved', value: '${stats.resolvedComplaints}', icon: Icons.check_circle_outline),
        _StatCard(title: 'Critical', value: '${stats.criticalComplaints}', icon: Icons.error_outline),
        _StatCard(title: 'Top Category', value: stats.topCategories.keys.first, icon: Icons.category),
      ],
    );
  }

  Widget _buildLiveFeed(BuildContext context, List<dynamic> complaints) {
    if (complaints.isEmpty) {
      return const Center(child: Text('No complaints found.'));
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: complaints.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final complaint = complaints[index];
        return GlassCard(
          child: ListTile(
            leading: Icon(
              Icons.report_problem,
              color: complaint.severity.toLowerCase() == 'critical' ? Colors.red : Colors.orange,
            ),
            title: Text(
              complaint.recommendedProject,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${complaint.category} • Priority: ${complaint.aiPriorityScore}',
            ),
            trailing: const Icon(Icons.chevron_right),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value, required this.icon});

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class SmartSearchWidget extends ConsumerStatefulWidget {
  const SmartSearchWidget({super.key});

  @override
  ConsumerState<SmartSearchWidget> createState() => _SmartSearchWidgetState();
}

class _SmartSearchWidgetState extends ConsumerState<SmartSearchWidget> {
  final _controller = TextEditingController();
  String _response = '';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 16),
          const Text('AI Smart Search', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: _isLoading 
                ? _buildChatShimmer()
                : Text(_response, style: const TextStyle(fontSize: 16)),
            ),
          ),
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: 'e.g. Which village needs road repairs?',
              suffixIcon: IconButton(
                icon: const Icon(Icons.send),
                onPressed: () async {
                  if (_controller.text.isEmpty) return;
                  setState(() => _isLoading = true);
                  try {
                    final useCase = ref.read(aiAnalysisUseCasesProvider);
                    final res = await useCase.smartSearch(_controller.text);
                    setState(() {
                      _response = res;
                      _isLoading = false;
                    });
                  } catch (e) {
                    setState(() {
                      _response = 'Error: $e';
                      _isLoading = false;
                    });
                  }
                },
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 250, height: 16, color: Colors.white, margin: const EdgeInsets.only(bottom: 8)),
          Container(width: 200, height: 16, color: Colors.white, margin: const EdgeInsets.only(bottom: 8)),
          Container(width: 280, height: 16, color: Colors.white),
        ],
      ),
    );
  }
}
