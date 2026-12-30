import 'package:equatable/equatable.dart';

enum PersonalDayPeriod { morning, afternoon, evening, night }

class PersonalTimeGreetingEntity extends Equatable {
  final PersonalDayPeriod period;
  final String greetingText;
  final String bannerAssetPath;
  final bool useLightForeground;

  const PersonalTimeGreetingEntity({
    required this.period,
    required this.greetingText,
    required this.bannerAssetPath,
    required this.useLightForeground,
  });

  @override
  List<Object?> get props => [
    period,
    greetingText,
    bannerAssetPath,
    useLightForeground,
  ];
}
