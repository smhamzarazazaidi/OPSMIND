import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme.dart';
import '../providers/pipeline_provider.dart';

class HorizontalPipelineStepper extends StatefulWidget {
  const HorizontalPipelineStepper({super.key});

  @override
  State<HorizontalPipelineStepper> createState() => _HorizontalPipelineStepperState();
}

class _HorizontalPipelineStepperState extends State<HorizontalPipelineStepper> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PipelineProvider>();
    final currentStep = provider.currentStep;

    final nodes = [
      {'label': 'INPUT',      'icon': LucideIcons.box,          'step': 1},
      {'label': 'CONFLICT',   'icon': LucideIcons.alertTriangle, 'step': 2},
      {'label': 'INSIGHT',    'icon': LucideIcons.brainCircuit,  'step': 3},
      {'label': 'IMPACT',     'icon': LucideIcons.trendingUp,    'step': 4},
      {'label': 'PLANNING',   'icon': LucideIcons.map,           'step': 5},
      {'label': 'CONSTRAINT', 'icon': LucideIcons.shieldAlert,   'step': 6},
      {'label': 'EXECUTION',  'icon': LucideIcons.playCircle,    'step': 7},
      {'label': 'RECOVERY',   'icon': LucideIcons.rotateCcw,     'step': 8},
      {'label': 'OUTCOME',    'icon': LucideIcons.checkCircle,   'step': 9},
    ];

    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.surfaceVariant)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: nodes.asMap().entries.map((entry) {
              final idx = entry.key;
              final node = entry.value;
              final step = node['step'] as int;

              final bool isComplete   = currentStep > step;
              final bool isProcessing = currentStep == step;
              final bool isError      = step == 7 && provider.logs.any((l) => l.status == 'error');
              final bool isRecovery   = step == 8 && currentStep == 8;

              Color color;
              if (isError) {
                color = AppColors.error;
              } else if (isRecovery) {
                color = AppColors.warning;
              } else if (isProcessing) {
                color = AppColors.accent1;
              } else if (isComplete) {
                color = AppColors.success;
              } else {
                color = AppColors.textSecondary.withValues(alpha: 0.3);
              }

              return Expanded(
                child: Row(
                  children: [
                    // Node
                    Tooltip(
                      message: node['label'] as String,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedBuilder(
                            animation: _animationController,
                            builder: (context, child) {
                              final scale = isProcessing ? (1.1 + 0.1 * (0.5 - (0.5 - _animationController.value).abs() * 2)) : 1.0;
                              return Transform.scale(
                                scale: scale,
                                child: Container(
                                  width: isMobile ? 24 : 32,
                                  height: isMobile ? 24 : 32,
                                  decoration: BoxDecoration(
                                    color: isProcessing ? color.withValues(alpha: 0.15) : (isComplete ? color.withValues(alpha: 0.1) : AppColors.background),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: color, width: isProcessing ? 2.5 : 1.5),
                                    boxShadow: (isProcessing || isRecovery || isError) ? [
                                      BoxShadow(
                                        color: color.withValues(alpha: 0.3),
                                        blurRadius: 6,
                                        spreadRadius: 1,
                                      )
                                    ] : [],
                                  ),
                                  child: Center(
                                    child: Icon(
                                      isComplete && !isProcessing ? LucideIcons.check : node['icon'] as IconData,
                                      size: isMobile ? 12 : 16,
                                      color: color,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          if (!isMobile) ...[
                            const SizedBox(height: 6),
                            Text(
                              node['label'] as String,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: isProcessing ? FontWeight.bold : FontWeight.normal,
                                color: isProcessing ? AppColors.textPrimary : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Line (except for the last node)
                    if (idx < nodes.length - 1)
                      Expanded(
                        child: Container(
                          height: 2,
                          margin: EdgeInsets.symmetric(horizontal: isMobile ? 2 : 4),
                          color: isComplete ? AppColors.success : AppColors.surfaceVariant,
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
          if (isMobile && currentStep >= 1 && currentStep <= 9) ...[
            const SizedBox(height: 8),
            Text(
              "ACTIVE STEP: ${nodes[currentStep - 1]['label'].toString().toUpperCase()}",
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                color: AppColors.accent2,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
