import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:intl/intl.dart';

class PersonalHabitModel extends PersonalHabitEntity {
  const PersonalHabitModel({
    required super.id,
    required super.ownerId,
    required super.name,
    super.iconKey,
    super.colorHex,
    super.frequencyType,
    super.scheduledDays,
    super.targetLabel,
    super.targetMinutes,
    required super.startDate,
    required super.createdAt,
    required super.updatedAt,
  });

  factory PersonalHabitModel.fromJson(Map<String, dynamic> json) {
    final rawDays = json['scheduled_days'];
    List<int> parsedDays = const [1, 2, 3, 4, 5, 6, 7];
    if (rawDays is List && rawDays.isNotEmpty) {
      parsedDays =
          rawDays
              .map(
                (e) => e is num ? e.toInt() : int.tryParse(e.toString()) ?? 0,
              )
              .where((d) => d >= 1 && d <= 7)
              .toSet()
              .toList()
            ..sort();
      if (parsedDays.isEmpty) {
        parsedDays = const [1, 2, 3, 4, 5, 6, 7];
      }
    }

    final startStr = json['start_date']?.toString() ?? '';
    final startDate = DateTime.tryParse(startStr) ?? DateTime.now();

    final createdStr = json['created_at']?.toString() ?? '';
    final createdAt = DateTime.tryParse(createdStr) ?? DateTime.now();

    final updatedStr = json['updated_at']?.toString() ?? '';
    final updatedAt = DateTime.tryParse(updatedStr) ?? createdAt;

    final targetLbl = json['target_label']?.toString();
    final rawTargetMin = json['target_minutes'];
    final targetMin = rawTargetMin is num
        ? rawTargetMin.toInt()
        : PersonalHabitEntity.parseTargetMinutes(targetLbl);

    return PersonalHabitModel(
      id: json['id']?.toString() ?? '',
      ownerId: json['owner_id']?.toString() ?? '',
      name: (json['name']?.toString() ?? '').trim(),
      iconKey: (json['icon_key']?.toString() ?? 'book').trim().toLowerCase(),
      colorHex: (json['color_hex']?.toString() ?? '#4CAF50').trim(),
      frequencyType: HabitFrequencyType.fromDb(
        json['frequency_type']?.toString(),
      ),
      scheduledDays: parsedDays,
      targetLabel: targetLbl,
      targetMinutes: targetMin,
      startDate: DateTime(startDate.year, startDate.month, startDate.day),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toInsertJson() {
    final normalizedDays = frequencyType == HabitFrequencyType.daily
        ? <int>[1, 2, 3, 4, 5, 6, 7]
        : (scheduledDays.where((d) => d >= 1 && d <= 7).toSet().toList()
            ..sort());

    final cleanTarget = targetLabel?.trim();
    return {
      'owner_id': ownerId,
      'name': name.trim(),
      'icon_key': iconKey.trim().toLowerCase(),
      'color_hex': colorHex.trim(),
      'frequency_type': frequencyType.dbValue,
      'scheduled_days': normalizedDays.isEmpty
          ? <int>[1, 2, 3, 4, 5, 6, 7]
          : normalizedDays,
      'target_label': (cleanTarget == null || cleanTarget.isEmpty)
          ? null
          : cleanTarget,
      'target_minutes':
          targetMinutes ?? PersonalHabitEntity.parseTargetMinutes(cleanTarget),
      'start_date': DateFormat('yyyy-MM-dd').format(startDate),
    };
  }
}

class PersonalHabitCompletionModel extends PersonalHabitCompletionEntity {
  const PersonalHabitCompletionModel({
    required super.id,
    required super.habitId,
    required super.ownerId,
    required super.completedOn,
    super.durationMinutes,
    super.xpEarned,
    required super.createdAt,
  });

  factory PersonalHabitCompletionModel.fromJson(Map<String, dynamic> json) {
    final dateStr = json['completed_on']?.toString() ?? '';
    final parsedDate = DateTime.tryParse(dateStr) ?? DateTime.now();
    final createdStr = json['created_at']?.toString() ?? '';
    final createdAt = DateTime.tryParse(createdStr) ?? DateTime.now();

    return PersonalHabitCompletionModel(
      id: json['id']?.toString() ?? '',
      habitId: json['habit_id']?.toString() ?? '',
      ownerId: json['owner_id']?.toString() ?? '',
      completedOn: DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 0,
      xpEarned: (json['xp_earned'] as num?)?.toInt() ?? 50,
      createdAt: createdAt,
    );
  }
}
