import 'package:bizos/core/widgets/empty_state.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_bloc.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_event.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_state.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_floating_add_button.dart';
import 'package:bizos/features/personal_life/presentation/widgets/time_mark_widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PersonalTimeMarkPage extends StatelessWidget {
  const PersonalTimeMarkPage({super.key});

  void _openAddTimeMarkSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTimeMarkSheet(
        onSave: (title, category, note) {
          context.read<PersonalLifeBloc>().add(
            AddTimeMarkEvent(title: title, category: category, note: note),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Time Mark')),
      floatingActionButton: PersonalFloatingAddButton(
        onPressed: () => _openAddTimeMarkSheet(context),
      ),
      body: BlocBuilder<PersonalLifeBloc, PersonalLifeState>(
        builder: (context, state) {
          if (state is! PersonalLifeLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          final marks = state.overview.timeMarks;

          if (marks.isEmpty) {
            return const EmptyState(
              icon: Icons.access_time_rounded,
              title: 'No Time Marks Logged',
              message:
                  'Tap + to stamp key milestones and focus blocks throughout your day.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
            physics: const BouncingScrollPhysics(),
            itemCount: marks.length,
            itemBuilder: (context, index) {
              final mark = marks[index];
              return TimeMarkTimelineTile(
                timeMark: mark,
                isLast: index == marks.length - 1,
                onDelete: () {
                  context.read<PersonalLifeBloc>().add(
                    DeleteTimeMarkEvent(mark.id),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
