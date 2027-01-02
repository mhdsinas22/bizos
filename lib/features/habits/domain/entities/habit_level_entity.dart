import 'package:bizos/core/constants/app_images.dart';
import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

class HabitLevelConfig extends Equatable {
  final int level;
  final String title;
  final String subtitle;
  final int minDays;
  final int nextLevelDays;
  final int minXp;
  final int nextLevelXp;
  final String badgeAsset;
  final String backgroundAsset;
  final Color accentColor;
  final bool useLightForeground;

  const HabitLevelConfig({
    required this.level,
    required this.title,
    required this.subtitle,
    required this.minDays,
    required this.nextLevelDays,
    required this.minXp,
    required this.nextLevelXp,
    required this.badgeAsset,
    required this.backgroundAsset,
    required this.accentColor,
    this.useLightForeground = false,
  });

  bool get isMaxLevel => level >= 6;

  static const List<HabitLevelConfig> allLevels = [
    HabitLevelConfig(
      level: 1,
      title: 'Starter',
      subtitle: 'Begin your habit journey and build momentum.',
      minDays: 0,
      nextLevelDays: 3,
      minXp: 0,
      nextLevelXp: 300,
      badgeAsset: AppImages.habitLevel1Badge,
      backgroundAsset: AppImages.habitLevel1Background,
      accentColor: Color(0xFF4CAF50),
    ),
    HabitLevelConfig(
      level: 2,
      title: 'Consistent',
      subtitle: 'Keep showing up and build a steady routine.',
      minDays: 3,
      nextLevelDays: 10,
      minXp: 300,
      nextLevelXp: 1000,
      badgeAsset: AppImages.habitLevel2Badge,
      backgroundAsset: AppImages.habitLevel2Background,
      accentColor: Color(0xFFF59E0B),
    ),
    HabitLevelConfig(
      level: 3,
      title: 'Habit Builder',
      subtitle: 'Turn daily actions into lasting habits.',
      minDays: 10,
      nextLevelDays: 20,
      minXp: 1000,
      nextLevelXp: 2000,
      badgeAsset: AppImages.habitLevel3Badge,
      backgroundAsset: AppImages.habitLevel3Background,
      accentColor: Color(0xFF0EA5E9),
    ),
    HabitLevelConfig(
      level: 4,
      title: 'Disciplined',
      subtitle: 'Maintain your habits for 30+ days.',
      minDays: 20,
      nextLevelDays: 30,
      minXp: 2000,
      nextLevelXp: 3000,
      badgeAsset: AppImages.habitLevel4Badge,
      backgroundAsset: AppImages.habitLevel4Background,
      accentColor: Color(0xFF8B5CF6),
    ),
    HabitLevelConfig(
      level: 5,
      title: 'Dedicated',
      subtitle: 'Unwavering commitment across every week.',
      minDays: 30,
      nextLevelDays: 60,
      minXp: 3000,
      nextLevelXp: 6000,
      badgeAsset: AppImages.habitLevel5Badge,
      backgroundAsset: AppImages.habitLevel5Background,
      accentColor: Color(0xFFEC4899),
    ),
    HabitLevelConfig(
      level: 6,
      title: 'Master',
      subtitle: 'Peak mastery — discipline is your lifestyle.',
      minDays: 60,
      nextLevelDays: 60,
      minXp: 6000,
      nextLevelXp: 6000,
      badgeAsset: AppImages.habitLevel6Badge,
      backgroundAsset: AppImages.habitLevel6Background,
      accentColor: Color(0xFFF59E0B),
      useLightForeground: true,
    ),
  ];

  static HabitLevelConfig forLevel(int level) {
    final clamped = level.clamp(1, allLevels.length);
    return allLevels[clamped - 1];
  }

  static HabitLevelConfig fromActiveDays(int activeDays) {
    final days = activeDays < 0 ? 0 : activeDays;
    for (int i = allLevels.length - 1; i >= 0; i--) {
      if (days >= allLevels[i].minDays) {
        return allLevels[i];
      }
    }
    return allLevels.first;
  }

  static HabitLevelConfig fromXp(int xp) {
    final safeXp = xp < 0 ? 0 : xp;
    for (int i = allLevels.length - 1; i >= 0; i--) {
      if (safeXp >= allLevels[i].minXp) {
        return allLevels[i];
      }
    }
    return allLevels.first;
  }

  HabitLevelConfig? get nextLevel =>
      isMaxLevel ? null : allLevels[level]; // 1-indexed -> next is index `level`

  double daysProgress(int activeDays) {
    if (isMaxLevel) return 1.0;
    if (nextLevelDays <= 0) return 0.0;
    return (activeDays / nextLevelDays).clamp(0.0, 1.0);
  }

  int daysRemaining(int activeDays) {
    if (isMaxLevel) return 0;
    final left = nextLevelDays - activeDays;
    return left > 0 ? left : 0;
  }

  double xpProgress(int currentXp) {
    if (isMaxLevel) return 1.0;
    if (nextLevelXp <= minXp) return 1.0;
    return (currentXp / nextLevelXp).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [
    level,
    title,
    subtitle,
    minDays,
    nextLevelDays,
    minXp,
    nextLevelXp,
    badgeAsset,
    backgroundAsset,
    useLightForeground,
  ];
}

class HabitAchievementBadge extends Equatable {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool isUnlocked;

  const HabitAchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.isUnlocked,
  });

  @override
  List<Object?> get props => [id, title, description, isUnlocked];
}
