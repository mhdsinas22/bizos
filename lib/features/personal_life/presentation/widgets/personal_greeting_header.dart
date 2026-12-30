import 'package:bizos/features/personal_life/domain/entities/personal_time_greeting_entity.dart';
import 'package:bizos/features/personal_life/domain/usecases/resolve_personal_time_greeting_usecase.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class PersonalGreetingHeader extends StatelessWidget {
  final VoidCallback onCustomizeTap;
  final PersonalTimeGreetingEntity? greetingTheme;
  final DateTime? currentTime;

  const PersonalGreetingHeader({
    super.key,
    required this.onCustomizeTap,
    this.greetingTheme,
    this.currentTime,
  });

  Color _resolveTitleColor(PersonalTimeGreetingEntity theme) {
    if (theme.useLightForeground) {
      return Colors.white;
    }
    if (theme.period == PersonalDayPeriod.evening) {
      return const Color(0xFF1E1B4B);
    }
    return const Color(0xFF0F172A);
  }

  Color _resolveSubtitleColor(PersonalTimeGreetingEntity theme) {
    switch (theme.period) {
      case PersonalDayPeriod.morning:
        return const Color(0xFF52637A);
      case PersonalDayPeriod.afternoon:
        return const Color(0xFF1E3A5F);
      case PersonalDayPeriod.evening:
        return const Color(0xFF312E81);
      case PersonalDayPeriod.night:
        return const Color(0xFFCBD5E1);
    }
  }

  Color _resolveButtonBackground(PersonalTimeGreetingEntity theme) {
    switch (theme.period) {
      case PersonalDayPeriod.morning:
        return const Color(0xFFF1F5F9).withValues(alpha: 0.90);
      case PersonalDayPeriod.afternoon:
        return Colors.white.withValues(alpha: 0.56);
      case PersonalDayPeriod.evening:
        return Colors.white.withValues(alpha: 0.38);
      case PersonalDayPeriod.night:
        return Colors.white.withValues(alpha: 0.14);
    }
  }

  Color _resolveButtonBorder(PersonalTimeGreetingEntity theme) {
    switch (theme.period) {
      case PersonalDayPeriod.morning:
        return Colors.black.withValues(alpha: 0.05);
      case PersonalDayPeriod.afternoon:
        return Colors.white.withValues(alpha: 0.65);
      case PersonalDayPeriod.evening:
        return Colors.white.withValues(alpha: 0.48);
      case PersonalDayPeriod.night:
        return Colors.white.withValues(alpha: 0.22);
    }
  }

  Color _resolveButtonIconColor(PersonalTimeGreetingEntity theme) {
    switch (theme.period) {
      case PersonalDayPeriod.morning:
        return const Color(0xFF475569);
      case PersonalDayPeriod.afternoon:
        return const Color(0xFF1E3A5F);
      case PersonalDayPeriod.evening:
        return const Color(0xFF1E1B4B);
      case PersonalDayPeriod.night:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = currentTime ?? DateTime.now();
    final activeTheme =
        greetingTheme ?? const ResolvePersonalTimeGreetingUseCase()(now);
    final dateText = DateFormat('EEEE, MMMM d').format(now);

    final titleColor = _resolveTitleColor(activeTheme);
    final subtitleColor = _resolveSubtitleColor(activeTheme);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        ...previousChildren,
                        ?currentChild,
                      ],
                    );
                  },
                  child: Text(
                    activeTheme.greetingText,
                    key: ValueKey(activeTheme.greetingText),
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: titleColor,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateText,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: subtitleColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onCustomizeTap,
              customBorder: const CircleBorder(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _resolveButtonBackground(activeTheme),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _resolveButtonBorder(activeTheme),
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  size: 21,
                  color: _resolveButtonIconColor(activeTheme),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
