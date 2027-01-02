import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

const Color kHabitGreen = Color(0xFF28A726);
const Color kHabitGreenDark = Color(0xFF1D8A1B);
const Color kHabitGreenSoft = Color(0xFFEAF8EA);
const List<Color> kHabitGradientColors = [
  Color(0xFF34B82E),
  Color(0xFF1F931C),
];

String? watchHabitOwnerId(BuildContext context) {
  try {
    final user = context.watch<AuthBloc>().state.user;
    if (user != null && user.id.isNotEmpty) return user.id;
  } catch (_) {}
  try {
    return context.watch<HabitsBloc>().state.ownerId;
  } catch (_) {}
  return null;
}

String? readHabitOwnerId(BuildContext context) {
  try {
    final user = context.read<AuthBloc>().state.user;
    if (user != null && user.id.isNotEmpty) return user.id;
  } catch (_) {}
  try {
    return context.read<HabitsBloc>().state.ownerId;
  } catch (_) {}
  return null;
}
