import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/personal_life/domain/entities/diary_entry_entity.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class DiaryEntryCard extends StatelessWidget {
  final DiaryEntryEntity entry;
  final VoidCallback onDelete;

  const DiaryEntryCard({
    super.key,
    required this.entry,
    required this.onDelete,
  });

  IconData _moodIcon(DiaryMood mood) {
    switch (mood) {
      case DiaryMood.great:
        return Icons.wb_sunny_rounded;
      case DiaryMood.calm:
        return Icons.spa_rounded;
      case DiaryMood.focused:
        return Icons.bolt_rounded;
      case DiaryMood.grateful:
        return Icons.favorite_rounded;
      case DiaryMood.reflective:
        return Icons.auto_awesome_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF56A618).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _moodIcon(entry.mood),
                      size: 14,
                      color: const Color(0xFF4B9912),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      entry.moodLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4B9912),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                DateFormat('MMM d · h:mm a').format(entry.createdAt),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
              IconButton(
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: isDark
                      ? const Color(0xFF64748B)
                      : const Color(0xFF94A3B8),
                ),
                padding: const EdgeInsets.only(left: 8),
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            entry.title,
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            entry.content,
            style: TextStyle(
              fontSize: 14,
              height: 1.48,
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }
}

class AddDiaryEntrySheet extends StatefulWidget {
  final void Function(String title, String content, DiaryMood mood) onSave;

  const AddDiaryEntrySheet({super.key, required this.onSave});

  @override
  State<AddDiaryEntrySheet> createState() => AddDiaryEntrySheetState();
}

class AddDiaryEntrySheetState extends State<AddDiaryEntrySheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  DiaryMood _selectedMood = DiaryMood.focused;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (title.isEmpty || content.isEmpty) return;
    widget.onSave(title, content, _selectedMood);
    Navigator.pop(context);
  }

  String _moodLabel(DiaryMood mood) {
    switch (mood) {
      case DiaryMood.great:
        return 'Great';
      case DiaryMood.calm:
        return 'Calm';
      case DiaryMood.focused:
        return 'Focused';
      case DiaryMood.grateful:
        return 'Grateful';
      case DiaryMood.reflective:
        return 'Reflective';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'New Diary Entry',
                  style: TextStyle(
                    fontSize: 18.5,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: DiaryMood.values.map((mood) {
                final selected = _selectedMood == mood;
                return ChoiceChip(
                  label: Text(_moodLabel(mood)),
                  selected: selected,
                  selectedColor: const Color(
                    0xFF56A618,
                  ).withValues(alpha: 0.18),
                  labelStyle: TextStyle(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? const Color(0xFF4B9912)
                        : (isDark ? Colors.white70 : const Color(0xFF475569)),
                  ),
                  onSelected: (_) => setState(() => _selectedMood = mood),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Headline',
                hintText: 'What stood out today?',
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _contentController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Reflection',
                hintText: 'Write your thoughts, wins, or reflections...',
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF56A618),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Save Entry',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
