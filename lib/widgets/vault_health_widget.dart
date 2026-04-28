import 'package:flutter/material.dart';
import '../theme.dart';

/// Represents a single vault health milestone step
class VaultHealthStep {
  final String id;
  final String label;        // e.g. "Complete your profile"
  final String shortLabel;   // e.g. "Profile"
  final IconData icon;
  final bool isComplete;
  final int weight;          // Percentage contribution to total score

  const VaultHealthStep({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.isComplete,
    this.weight = 10,
  });
}

class VaultHealthWidget extends StatelessWidget {
  final int percentage;
  final String status;
  final VoidCallback? onTap;
  final String? nextAction;
  final List<VaultHealthStep> steps;

  const VaultHealthWidget({
    super.key,
    required this.percentage,
    required this.status,
    this.onTap,
    this.nextAction,
    this.steps = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Derive status label from percentage
    final statusLabel = percentage >= 100
        ? 'Excellent'
        : percentage >= 70
            ? 'Strong'
            : percentage >= 40
                ? 'Secured'
                : percentage >= 20
                    ? 'Getting Started'
                    : 'Just Begun';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                : [Colors.white, const Color(0xFFF1F5F9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Circular Progress
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 74,
                      height: 74,
                      child: CircularProgressIndicator(
                        value: percentage / 100,
                        strokeWidth: 8,
                        strokeCap: StrokeCap.round,
                        backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          percentage >= 100 ? Colors.green : theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    Text(
                      '$percentage%',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
                const SizedBox(width: 24),
                // Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vault Health Score',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        status.isNotEmpty ? status : statusLabel,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Progress mini-bar
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: (percentage / 100).clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: percentage >= 100
                                  ? const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)])
                                  : AppTheme.brandGradient,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded,
                    color: theme.colorScheme.primary.withValues(alpha: 0.4)),
              ],
            ),

            // Step dots (visual progress indicator)
            if (steps.isNotEmpty) ...[
              const SizedBox(height: 16),
              _StepDots(steps: steps, theme: theme),
            ],

            // "Next: ..." actionable tip
            if (nextAction != null && nextAction!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 18,
                      color: theme.colorScheme.primary.withValues(alpha: 0.6),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        nextAction!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: theme.colorScheme.primary.withValues(alpha: 0.4),
                    ),
                  ],
                ),
              ),
            ],

            // 100% celebration
            if (percentage >= 100) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_rounded, size: 18, color: Colors.green),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your vault is fully secured. All essential steps are complete.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Row of small dots showing step completion status
class _StepDots extends StatelessWidget {
  final List<VaultHealthStep> steps;
  final ThemeData theme;

  const _StepDots({required this.steps, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(steps.length, (i) {
        final step = steps[i];
        final isComplete = step.isComplete;
        return Expanded(
          child: Tooltip(
            message: '${step.shortLabel}: ${isComplete ? "Done ✓" : "Pending"}',
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: i < steps.length - 1 ? 3 : 0),
              decoration: BoxDecoration(
                color: isComplete
                    ? Colors.green.withValues(alpha: 0.7)
                    : theme.colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        );
      }),
    );
  }
}
