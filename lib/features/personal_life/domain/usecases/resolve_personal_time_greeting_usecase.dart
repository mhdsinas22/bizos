import 'package:bizos/core/constants/app_images.dart';
import 'package:bizos/features/personal_life/domain/entities/personal_time_greeting_entity.dart';

class ResolvePersonalTimeGreetingUseCase {
  const ResolvePersonalTimeGreetingUseCase();

  PersonalTimeGreetingEntity call([DateTime? dateTime]) {
    final current = dateTime ?? DateTime.now();
    final hour = current.hour;

    if (hour >= 5 && hour < 12) {
      return const PersonalTimeGreetingEntity(
        period: PersonalDayPeriod.morning,
        greetingText: 'Good Morning 👋',
        bannerAssetPath: AppImages.personalDashboardHeaderGreetingGoodMoring,
        useLightForeground: false,
      );
    }

    if (hour >= 12 && hour < 17) {
      return const PersonalTimeGreetingEntity(
        period: PersonalDayPeriod.afternoon,
        greetingText: 'Good Afternoon 👋',
        bannerAssetPath: AppImages.personalDashboardHeaderGreetingGoodAfterNoon,
        useLightForeground: false,
      );
    }

    if (hour >= 17 && hour < 21) {
      return const PersonalTimeGreetingEntity(
        period: PersonalDayPeriod.evening,
        greetingText: 'Good Evening 👋',
        bannerAssetPath: AppImages.personalDashboardHeaderGreetingGoodEvening,
        useLightForeground: false,
      );
    }

    return const PersonalTimeGreetingEntity(
      period: PersonalDayPeriod.night,
      greetingText: 'Good Night 🌙',
      bannerAssetPath: AppImages.personalDashboardHeaderGreetingGoodNight,
      useLightForeground: true,
    );
  }
}
