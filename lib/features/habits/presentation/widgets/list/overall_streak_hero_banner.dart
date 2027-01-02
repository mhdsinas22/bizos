import 'package:bizos/core/constants/app_images.dart';
import 'package:bizos/core/widgets/rounded_image_card.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

class OverallStreakHeroBanner extends StatelessWidget {
  final int streakDays;

  const OverallStreakHeroBanner({super.key, required this.streakDays});

  @override
  Widget build(BuildContext context) {
    return RoundedImageCard(
      imageAsset: AppImages.habitLevel1Background,
      imageOpacity: 0.28,
      imageAlignment: Alignment.bottomRight,
      height: 108,
      borderRadius: 22,
      padding: EdgeInsets.zero,
      backgroundGradient: const LinearGradient(
        colors: [Color(0xFF1F8F24), Color(0xFF42B834)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
      boxShadow: [
        BoxShadow(
          color: kHabitGreen.withValues(alpha: 0.25),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ],
      child: Stack(
        children: [
          Positioned(
            right: 16,
            bottom: -6,
            child: Icon(
              Icons.landscape_rounded,
              size: 88,
              color: Colors.white.withValues(alpha: 0.24),
            ),
          ),
          const Positioned(
            right: 48,
            top: 14,
            child: Icon(
              Icons.flag_rounded,
              size: 26,
              color: Color(0xFFFACC15),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_fire_department_rounded,
                    size: 36,
                    color: Color(0xFFFFB020),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$streakDays ${streakDays == 1 ? 'Day' : 'Days'}',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.6,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Overall Streak',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
