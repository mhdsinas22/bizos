import 'package:bizos/core/widgets/empty_state.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_bloc.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_event.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_state.dart';
import 'package:bizos/features/personal_life/presentation/widgets/diary_widgets.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_floating_add_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PersonalDiaryPage extends StatelessWidget {
  const PersonalDiaryPage({super.key});

  void _openAddDiarySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddDiaryEntrySheet(
        onSave: (title, content, mood) {
          context.read<PersonalLifeBloc>().add(
            AddDiaryEntryEvent(title: title, content: content, mood: mood),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Personal Diary')),
      floatingActionButton: PersonalFloatingAddButton(
        onPressed: () => _openAddDiarySheet(context),
      ),
      body: BlocBuilder<PersonalLifeBloc, PersonalLifeState>(
        builder: (context, state) {
          if (state is! PersonalLifeLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          final entries = state.overview.diaryEntries;

          if (entries.isEmpty) {
            return const EmptyState(
              icon: Icons.menu_book_rounded,
              title: 'Your Diary is Empty',
              message: 'Tap + to capture daily thoughts, wins, and gratitude.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            physics: const BouncingScrollPhysics(),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final entry = entries[index];
              return DiaryEntryCard(
                entry: entry,
                onDelete: () {
                  context.read<PersonalLifeBloc>().add(
                    DeleteDiaryEntryEvent(entry.id),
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
