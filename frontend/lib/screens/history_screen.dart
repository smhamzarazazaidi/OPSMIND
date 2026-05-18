import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/pipeline_provider.dart';
import '../theme.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PipelineProvider>().fetchHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PipelineProvider>();
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("OPERATIONAL ARCHIVE // HISTORY", style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 2)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(MediaQuery.of(context).size.width < 600 ? 16 : 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeInDown(
              child: Text(
                'Historical Mission Records',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontSize: MediaQuery.of(context).size.width < 600 ? 24 : null,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            FadeInDown(
              delay: const Duration(milliseconds: 100),
              child: Text(
                'Review previous autonomous executions and risk reduction outcomes.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: MediaQuery.of(context).size.width < 600 ? 14 : null,
                    ),
              ),
            ),
            const SizedBox(height: 32),
            Expanded(
              child: provider.history.isEmpty 
                ? _buildEmptyState(context)
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: provider.history.length,
                    itemBuilder: (context, index) {
                      final item = provider.history[index];
                      final date = DateTime.parse(item['timestamp']);
                      final beforeRisk = (item['metrics_before']['risk_score'] ?? 0).toDouble();
                      final afterRisk = (item['metrics_after']['risk_score'] ?? 0).toDouble();
                      final bool isMobile = MediaQuery.of(context).size.width < 600;
                      
                      return FadeInUp(
                        delay: Duration(milliseconds: index * 50),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.surfaceVariant),
                          ),
                          padding: EdgeInsets.all(isMobile ? 16 : 24),
                          child: isMobile
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(LucideIcons.archive, color: AppColors.accent2, size: 20),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            "SESSION: ${item['session_id'].toString().toUpperCase()}",
                                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 14),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        _buildStatusChip(context, "SUCCESS"),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        _buildMiniMetric(context, "RISK REDUCTION", "${(beforeRisk - afterRisk).toInt()}%", AppColors.success),
                                        _buildMiniMetric(context, "TIMESTAMP", DateFormat('MMM dd, HH:mm').format(date), AppColors.textSecondary),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton(
                                        onPressed: () {
                                          context.read<PipelineProvider>().loadArchivedSession(item);
                                          Navigator.pushNamed(context, '/pipeline');
                                        },
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(color: AppColors.surfaceVariant),
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                        ),
                                        child: const Text("VIEW REPORT"),
                                      ),
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppColors.accent2.withValues(alpha: 0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(LucideIcons.archive, color: AppColors.accent2, size: 24),
                                    ),
                                    const SizedBox(width: 20),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  "SESSION: ${item['session_id'].toString().toUpperCase()}", 
                                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 16),
                                              _buildStatusChip(context, "SUCCESS"),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              _buildMiniMetric(context, "RISK REDUCTION", "${(beforeRisk - afterRisk).toInt()}%", AppColors.success),
                                              const SizedBox(width: 24),
                                              _buildMiniMetric(context, "TIMESTAMP", DateFormat('MMM dd, HH:mm').format(date), AppColors.textSecondary),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 20),
                                    OutlinedButton(
                                      onPressed: () {
                                        context.read<PipelineProvider>().loadArchivedSession(item);
                                        Navigator.pushNamed(context, '/pipeline');
                                      },
                                      style: OutlinedButton.styleFrom(
                                        side: BorderSide(color: AppColors.surfaceVariant),
                                      ),
                                      child: const Text("VIEW REPORT"),
                                    ),
                                  ],
                                ),
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Text(
        status,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.success, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildMiniMetric(BuildContext context, String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9)),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.folderSearch, size: 64, color: AppColors.surfaceVariant),
          const SizedBox(height: 24),
          Text(
            'No archived missions found.',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
