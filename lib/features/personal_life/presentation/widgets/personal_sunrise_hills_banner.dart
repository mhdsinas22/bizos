import 'package:bizos/features/personal_life/domain/entities/personal_time_greeting_entity.dart';
import 'package:bizos/features/personal_life/domain/usecases/resolve_personal_time_greeting_usecase.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_greeting_header.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_life_hero_card.dart';
import 'package:material_ui/material_ui.dart';

class PersonalSunriseHillsBanner extends StatelessWidget {
  final VoidCallback onCustomizeTap;
  final VoidCallback onPersonalLifeTap;
  final PersonalTimeGreetingEntity? greetingTheme;
  final DateTime? currentTime;

  const PersonalSunriseHillsBanner({
    super.key,
    required this.onCustomizeTap,
    required this.onPersonalLifeTap,
    this.greetingTheme,
    this.currentTime,
  });

  @override
  Widget build(BuildContext context) {
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final now = currentTime ?? DateTime.now();
    final activeTheme =
        greetingTheme ?? const ResolvePersonalTimeGreetingUseCase()(now);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Time-of-Day Scenic Artwork (Morning / Afternoon / Evening / Night)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 188,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 550),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: SizedBox.expand(
                    key: ValueKey(activeTheme.bannerAssetPath),
                    child: Image.asset(
                      activeTheme.bannerAssetPath,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0.16, 0.0),
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                ),

                // Smooth bottom fade into scaffold background behind Personal Life card
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 56,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          scaffoldBg.withValues(alpha: 0.0),
                          scaffoldBg.withValues(alpha: 0.68),
                          scaffoldBg,
                        ],
                        stops: const [0.0, 0.62, 1.0],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Foreground Content: Dynamic Greeting + Overlapping Personal Life Hero Card
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PersonalGreetingHeader(
              onCustomizeTap: onCustomizeTap,
              greetingTheme: activeTheme,
              currentTime: now,
            ),
            const SizedBox(height: 60),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: PersonalLifeHeroCard(onTap: onPersonalLifeTap),
            ),
          ],
        ),
      ],
    );
  }
}
