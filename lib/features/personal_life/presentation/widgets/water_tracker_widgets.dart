import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/personal_life/domain/entities/water_intake_entity.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_feature_icons.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class WaterProgressHeroCard extends StatelessWidget {
  final WaterIntakeSummaryEntity summary;
  final VoidCallback onEditGoal;

  const WaterProgressHeroCard({
    super.key,
    required this.summary,
    required this.onEditGoal,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pct = (summary.progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF102A43), const Color(0xFF0B1F33)]
              : [const Color(0xFFE0F2FE), const Color(0xFFF0F9FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF1E3A5F) : const Color(0xFFBAE6FD),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const PersonalWaterDropIcon(size: 46),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${summary.currentLiters.toStringAsFixed(1)} L / ${summary.goalLiters.toStringAsFixed(1)} L',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF0C4A6E),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$pct% of daily hydration target',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? const Color(0xFF93C5FD)
                            : const Color(0xFF0369A1),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onEditGoal,
                icon: const Icon(Icons.flag_outlined, size: 16),
                label: const Text('Goal'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF0284C7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: summary.progress,
              minHeight: 11,
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.12)
                  : Colors.white,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF0284C7),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WaterQuickAddChip extends StatelessWidget {
  final int amountMl;
  final String label;
  final VoidCallback onTap;

  const WaterQuickAddChip({
    super.key,
    required this.amountMl,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? AppTheme.darkBorder : const Color(0xFFE2E8F0),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              child: Column(
                children: [
                  const Icon(
                    Icons.water_drop_rounded,
                    color: Color(0xFF0284C7),
                    size: 22,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '+$amountMl ml',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WaterLogItemTile extends StatelessWidget {
  final WaterLogEntryEntity log;
  final VoidCallback onRemove;

  const WaterLogItemTile({
    super.key,
    required this.log,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF0284C7).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.local_drink_rounded,
              size: 19,
              color: Color(0xFF0284C7),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.label,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  DateFormat('h:mm a').format(log.loggedAt),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '+${log.amountMl} ml',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0284C7),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            onPressed: onRemove,
            icon: Icon(
              Icons.close_rounded,
              size: 18,
              color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
            ),
            tooltip: 'Remove entry',
          ),
        ],
      ),
    );
  }
}
