import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/widgets/gradient_cta_button.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_event.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_state.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_icon_catalog.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:bizos/features/habits/presentation/widgets/form/create_habit_hero_banner.dart';
import 'package:bizos/features/habits/presentation/widgets/form/habit_form_card.dart';
import 'package:bizos/features/habits/presentation/widgets/form/habit_icon_picker_sheet.dart';
import 'package:bizos/features/habits/presentation/widgets/form/habit_target_picker_sheet.dart';
import 'package:bizos/features/habits/presentation/widgets/form/select_habit_days_dialog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class AddEditHabitPage extends StatefulWidget {
  final PersonalHabitEntity? existingHabit;

  const AddEditHabitPage({super.key, this.existingHabit});

  @override
  State<AddEditHabitPage> createState() => _AddEditHabitPageState();
}

class _AddEditHabitPageState extends State<AddEditHabitPage> {
  late final TextEditingController _nameController;
  late String _selectedIconKey;
  late HabitFrequencyType _frequencyType;
  late List<int> _selectedDays;
  late String _targetLabel;
  late DateTime _startDate;
  bool _awaitingSubmitCompletion = false;

  bool get _isEditing => widget.existingHabit != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingHabit;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _selectedIconKey = existing?.iconKey ?? 'fitness';
    _frequencyType = existing?.frequencyType ?? HabitFrequencyType.daily;
    _selectedDays = existing != null
        ? ([...existing.scheduledDays]..sort())
        : <int>[1, 2, 3, 4, 5, 6, 7];
    _targetLabel = existing?.targetLabel?.trim() ?? '30 min';
    final now = DateTime.now();
    _startDate = existing?.startDate ?? DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String get _daysDisplayText {
    final sorted = [..._selectedDays]..sort();
    if (_frequencyType == HabitFrequencyType.daily || sorted.length >= 7) {
      return 'Every day (Mon – Sun)';
    }
    if (sorted.length == 5 &&
        sorted[0] == 1 &&
        sorted[1] == 2 &&
        sorted[2] == 3 &&
        sorted[3] == 4 &&
        sorted[4] == 5) {
      return 'Mon – Fri (Weekdays)';
    }
    if (sorted.length == 2 && sorted[0] == 6 && sorted[1] == 7) {
      return 'Sat – Sun (Weekends)';
    }
    return sorted
        .map((d) => PersonalHabitEntity.shortWeekdayNames[d - 1])
        .join(', ');
  }

  void _handleFrequencyChanged(HabitFrequencyType nextFrequency) {
    setState(() {
      _frequencyType = nextFrequency;
      if (nextFrequency == HabitFrequencyType.daily) {
        _selectedDays = [1, 2, 3, 4, 5, 6, 7];
      } else if (nextFrequency == HabitFrequencyType.weekly &&
          _selectedDays.length == 7) {
        _selectedDays = [1, 3, 5, 7];
      }
    });

    if (nextFrequency == HabitFrequencyType.custom) {
      _openSelectDaysModal();
    }
  }

  Future<void> _openSelectDaysModal() async {
    final result = await showSelectHabitDaysDialog(
      context: context,
      initialDays: _selectedDays,
    );
    if (result != null && result.isNotEmpty && mounted) {
      setState(() {
        _selectedDays = [...result]..sort();
        if (_selectedDays.length == 7) {
          _frequencyType = HabitFrequencyType.daily;
        } else if (_frequencyType == HabitFrequencyType.daily) {
          _frequencyType = HabitFrequencyType.weekly;
        }
      });
    }
  }

  void _openMoreIconsSheet() {
    showHabitIconPickerSheet(
      context: context,
      selectedIconKey: _selectedIconKey,
      onIconSelected: (key) => setState(() => _selectedIconKey = key),
    );
  }

  Future<void> _openTargetPicker() async {
    final chosen = await showHabitTargetPickerSheet(
      context: context,
      currentTarget: _targetLabel,
    );
    if (chosen != null && mounted) {
      setState(() => _targetLabel = chosen);
    }
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(now.year - 2, 1, 1),
      lastDate: DateTime(now.year + 2, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _startDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a habit name.'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    final ownerId = readHabitOwnerId(context);
    if (ownerId == null || ownerId.isEmpty) return;

    final iconSpec = HabitIconCatalog.resolve(_selectedIconKey);
    final days = _frequencyType == HabitFrequencyType.daily
        ? <int>[1, 2, 3, 4, 5, 6, 7]
        : (_selectedDays.isEmpty ? <int>[1, 3, 5] : _selectedDays);
    final normalizedTarget = _targetLabel.trim().isEmpty
        ? null
        : _targetLabel.trim();

    HapticFeedback.mediumImpact();
    _awaitingSubmitCompletion = true;

    final bloc = context.read<HabitsBloc>();
    if (_isEditing) {
      bloc.add(
        UpdatePersonalHabitEvent(
          habitId: widget.existingHabit!.id,
          ownerId: ownerId,
          name: name,
          iconKey: iconSpec.key,
          colorHex: iconSpec.colorHex,
          frequencyType: _frequencyType,
          scheduledDays: days,
          targetLabel: normalizedTarget,
          startDate: _startDate,
        ),
      );
    } else {
      bloc.add(
        CreatePersonalHabitEvent(
          ownerId: ownerId,
          name: name,
          iconKey: iconSpec.key,
          colorHex: iconSpec.colorHex,
          frequencyType: _frequencyType,
          scheduledDays: days,
          targetLabel: normalizedTarget,
          startDate: _startDate,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HabitsBloc, HabitsState>(
      listener: (context, state) {
        if (!_awaitingSubmitCompletion) return;
        if (state.status == HabitsStatus.loaded &&
            state.actionSuccessMessage != null) {
          _awaitingSubmitCompletion = false;
          Navigator.of(context).pop(true);
        } else if (state.errorMessage != null &&
            state.status != HabitsStatus.submitting) {
          _awaitingSubmitCompletion = false;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(
            _isEditing ? 'Edit Habit' : 'Add Habit',
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CreateHabitHeroBanner(isEditing: _isEditing),
                      const SizedBox(height: 14),
                      HabitFormCard(
                        nameController: _nameController,
                        selectedIconKey: _selectedIconKey,
                        frequencyType: _frequencyType,
                        daysDisplayText: _daysDisplayText,
                        targetLabel: _targetLabel,
                        startDate: _startDate,
                        isEditing: _isEditing,
                        onIconSelected: (key) =>
                            setState(() => _selectedIconKey = key),
                        onOpenMoreIcons: _openMoreIconsSheet,
                        onFrequencyChanged: _handleFrequencyChanged,
                        onOpenSelectDays: _openSelectDaysModal,
                        onOpenTargetPicker: _openTargetPicker,
                        onPickStartDate: _pickStartDate,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: BlocBuilder<HabitsBloc, HabitsState>(
                  buildWhen: (prev, curr) => prev.status != curr.status,
                  builder: (context, state) {
                    return GradientCtaButton(
                      label: _isEditing ? 'Save Changes' : 'Create Habit',
                      icon: _isEditing
                          ? Icons.check_rounded
                          : Icons.add_rounded,
                      fontSize: 16.5,
                      isLoading: state.status == HabitsStatus.submitting,
                      gradientColors: kHabitGradientColors,
                      shadowColor: kHabitGreen,
                      onPressed: _submit,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
