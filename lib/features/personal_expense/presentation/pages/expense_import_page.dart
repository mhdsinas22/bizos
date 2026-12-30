import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/utils/currency_formatter.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/personal_expense/domain/entities/expense_import_entities.dart';
import 'package:bizos/features/personal_expense/domain/repository/personal_expense_import_repository.dart';
import 'package:bizos/features/personal_expense/domain/usecases/import_personal_expenses_usecase.dart';
import 'package:bizos/features/personal_expense/domain/usecases/parse_expense_csv_usecase.dart';
import 'package:bizos/features/personal_expense/domain/usecases/preview_expense_import_usecase.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/expense_import_bloc.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/expense_import_event.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/expense_import_state.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/personal_expense_bloc.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/personal_expense_category_bloc.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/personal_expense_category_event.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/personal_expense_event.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Import personal expenses from a CSV file: pick → preview → confirm → result.
class ExpenseImportPage extends StatelessWidget {
  const ExpenseImportPage({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const ExpenseImportPage());

  @override
  Widget build(BuildContext context) {
    final repository = context.read<PersonalExpenseImportRepository>();
    return BlocProvider(
      create: (_) => ExpenseImportBloc(
        parseUseCase: ParseExpenseCsvUseCase(),
        previewUseCase: PreviewExpenseImportUseCase(repository: repository),
        importUseCase: ImportPersonalExpensesUseCase(repository: repository),
      ),
      child: const _ExpenseImportView(),
    );
  }
}

class _ExpenseImportView extends StatelessWidget {
  const _ExpenseImportView();

  Future<void> _pickFile(BuildContext context) async {
    final bloc = context.read<ExpenseImportBloc>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['csv', 'txt'],
      );
      if (picked.isEmpty) return;
      final file = picked.first;
      final List<int> bytes;
      try {
        bytes = await file.readAsBytes();
      } catch (_) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Could not read the selected file.'),
            backgroundColor: AppTheme.error,
          ),
        );
        return;
      }
      bloc.add(ExpenseCsvFileSelected(bytes: bytes, fileName: file.name));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not open the file picker.'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  void _refreshExpenseData(BuildContext context) {
    final userId = context.read<AuthBloc>().state.user?.id ?? '';
    if (userId.isEmpty) return;
    context.read<PersonalExpenseBloc>().add(LoadPersonalExpenses(userId));
    context.read<PersonalExpenseCategoryBloc>().add(
      LoadPersonalCategoriesEvent(userId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Import Expenses (CSV)')),
      body: BlocConsumer<ExpenseImportBloc, ExpenseImportState>(
        listenWhen: (prev, next) => next is ExpenseImportSuccess,
        listener: (context, state) => _refreshExpenseData(context),
        builder: (context, state) {
          final Widget child;
          if (state is ExpenseImportProcessing) {
            child = _CenteredMessage(
              icon: null,
              title: state.message,
              busy: true,
            );
          } else if (state is ExpenseImportFailure) {
            child = _CenteredMessage(
              icon: Icons.error_outline,
              iconColor: AppTheme.error,
              title: 'Could not import this file',
              message: state.message,
              actionLabel: 'Choose another file',
              onAction: () => _pickFile(context),
            );
          } else if (state is ExpenseImportPreviewReady) {
            child = _PreviewView(
              state: state,
              onPickAnother: () => _pickFile(context),
            );
          } else if (state is ExpenseImportSuccess) {
            child = _ResultView(state: state);
          } else {
            child = _IntroView(onPick: () => _pickFile(context));
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: child,
            ),
          );
        },
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Intro
// -----------------------------------------------------------------------------

class _IntroView extends StatelessWidget {
  final VoidCallback onPick;

  const _IntroView({required this.onPick});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Icon(Icons.upload_file, size: 56, color: AppTheme.primaryColor),
        const SizedBox(height: 16),
        Text(
          'Import your personal expenses',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Dates, times, amounts and descriptions are imported exactly as they '
          'appear in the file. Existing categories are reused and missing '
          'ones are created for you. You will see a preview before anything '
          'is saved.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        _Section(
          title: 'Expected columns',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _ColumnHint('Date', 'Required — e.g. 2024-03-15 or 15/03/2024'),
              _ColumnHint('Time', 'Optional — e.g. 14:30 or 2:30 PM'),
              _ColumnHint('Category', 'Required'),
              _ColumnHint('Amount', 'Required — positive number, e.g. 1250.50'),
              _ColumnHint(
                'Currency',
                'Required — must match your account currency',
              ),
              _ColumnHint('Description', 'Optional'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onPick,
          icon: const Icon(Icons.folder_open),
          label: const Text('Choose CSV file'),
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: AppTheme.primaryOnColor,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }
}

class _ColumnHint extends StatelessWidget {
  final String name;
  final String hint;

  const _ColumnHint(this.name, this.hint);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              name,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(child: Text(hint, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Preview
// -----------------------------------------------------------------------------

class _PreviewView extends StatelessWidget {
  final ExpenseImportPreviewReady state;
  final VoidCallback onPickAnother;

  const _PreviewView({required this.state, required this.onPickAnother});

  @override
  Widget build(BuildContext context) {
    final parsed = state.parsed;
    final preview = state.preview;
    final alreadyImported = preview?.alreadyImportedRows.toSet() ?? <int>{};
    final identicalRows = parsed.identicalRowGroups.expand((g) => g).toSet();

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(
                      children: [
                        const Icon(Icons.description_outlined, size: 18),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            state.fileName,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        TextButton(
                          onPressed: state.isImporting ? null : onPickAnother,
                          child: const Text('Change file'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (state.importError != null)
                      _Banner(
                        color: AppTheme.error,
                        icon: Icons.error_outline,
                        text: state.importError!,
                      ),
                    if (parsed.hasCurrencyMismatch)
                      _Banner(
                        color: AppTheme.error,
                        icon: Icons.currency_exchange,
                        text:
                            'Import blocked: ${parsed.currencyMismatchRows.length} '
                            'row(s) use ${(parsed.foundCurrencies.toList()..remove(parsed.accountCurrency)).join(', ')} '
                            'but your account currency is ${parsed.accountCurrency}. '
                            'Amounts are never converted — fix the file and try again.',
                      ),
                    if (parsed.dateOrderAmbiguous ||
                        state.parsed.dateOrder == CsvDateOrder.monthDayYear)
                      _DateOrderSelector(
                        value: parsed.dateOrder,
                        ambiguous: parsed.dateOrderAmbiguous,
                        enabled: !state.isImporting,
                      ),
                    _StatsGrid(
                      stats: [
                        _Stat('Total CSV rows', '${parsed.totalRows}'),
                        _Stat(
                          'Valid expenses',
                          '${parsed.validRows.length}',
                          color: AppTheme.success,
                        ),
                        _Stat(
                          'Invalid rows',
                          '${parsed.errors.length}',
                          color: parsed.errors.isEmpty ? null : AppTheme.error,
                        ),
                        _Stat(
                          'Already imported',
                          '${alreadyImported.length}',
                          color: alreadyImported.isEmpty
                              ? null
                              : AppTheme.warning,
                        ),
                        _Stat(
                          'Will be imported',
                          '${preview?.rowsToImport ?? 0}',
                          color: AppTheme.primaryColor,
                        ),
                        _Stat(
                          'Total amount',
                          CurrencyFormatter.format(preview?.totalAmount ?? 0),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (preview != null) ...[
                      _Section(
                        title:
                            'Existing categories (${preview.existingCategories.length})',
                        subtitle: 'Expenses will be added to these categories.',
                        child: _ChipWrap(
                          labels: preview.existingCategories,
                          color: AppTheme.accentColor,
                          emptyText: 'None',
                        ),
                      ),
                      const SizedBox(height: 12),
                      _Section(
                        title:
                            'New categories (${preview.newCategories.length})',
                        subtitle: 'These will be created automatically.',
                        child: _ChipWrap(
                          labels: preview.newCategories,
                          color: AppTheme.info,
                          icon: Icons.add,
                          emptyText: 'No new categories needed',
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (alreadyImported.isNotEmpty || identicalRows.isNotEmpty)
                      _Section(
                        title: 'Potential duplicates',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (alreadyImported.isNotEmpty)
                              Text(
                                '${alreadyImported.length} row(s) were imported '
                                'before and will be skipped: '
                                '${_rowList(alreadyImported)}.',
                              ),
                            if (identicalRows.isNotEmpty) ...[
                              if (alreadyImported.isNotEmpty)
                                const SizedBox(height: 6),
                              Text(
                                'Identical rows inside this file (each is '
                                'imported as a separate expense): '
                                '${parsed.identicalRowGroups.map((g) => g.join(' & ')).join('; ')}.',
                              ),
                            ],
                          ],
                        ),
                      ),
                    if (parsed.errors.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _SectionHeader(
                        'Validation errors (${parsed.errors.length}) — '
                        'these rows will not be imported',
                        color: AppTheme.error,
                      ),
                    ],
                  ]),
                ),
              ),
              if (parsed.errors.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => _ErrorTile(error: parsed.errors[i]),
                      childCount: parsed.errors.length,
                    ),
                  ),
                ),
              if (parsed.validRows.isNotEmpty) ...[
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
                  sliver: SliverToBoxAdapter(
                    child: _SectionHeader('Expenses in this file'),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, i) {
                      final row = parsed.validRows[i];
                      return _RowTile(
                        row: row,
                        category:
                            preview?.resolvedCategories[row.rowNumber] ??
                            row.category,
                        alreadyImported: alreadyImported.contains(
                          row.rowNumber,
                        ),
                      );
                    }, childCount: parsed.validRows.length),
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
        _ImportBar(state: state),
      ],
    );
  }

  static String _rowList(Set<int> rows) {
    final sorted = rows.toList()..sort();
    final shown = sorted.take(20).map((r) => '$r').join(', ');
    return sorted.length > 20
        ? 'rows $shown and ${sorted.length - 20} more'
        : 'rows $shown';
  }
}

class _DateOrderSelector extends StatelessWidget {
  final CsvDateOrder value;
  final bool ambiguous;
  final bool enabled;

  const _DateOrderSelector({
    required this.value,
    required this.ambiguous,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _Section(
        title: 'Date format',
        subtitle: ambiguous
            ? 'Dates like 03/04/2024 can be read two ways. Confirm the format '
                  'used in your file.'
            : 'Detected from your file.',
        child: SegmentedButton<CsvDateOrder>(
          segments: const [
            ButtonSegment(
              value: CsvDateOrder.dayMonthYear,
              label: Text('DD/MM/YYYY'),
            ),
            ButtonSegment(
              value: CsvDateOrder.monthDayYear,
              label: Text('MM/DD/YYYY'),
            ),
          ],
          selected: {value},
          onSelectionChanged: enabled
              ? (s) => context.read<ExpenseImportBloc>().add(
                  ExpenseImportDateOrderChanged(s.first),
                )
              : null,
        ),
      ),
    );
  }
}

class _ImportBar extends StatelessWidget {
  final ExpenseImportPreviewReady state;

  const _ImportBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = state.preview?.rowsToImport ?? 0;
    String? hint;
    if (state.parsed.hasCurrencyMismatch) {
      hint = 'Fix the currency errors to continue.';
    } else if (state.parsed.validRows.isEmpty) {
      hint = 'No valid rows to import.';
    } else if (count == 0) {
      hint = 'All expenses in this file were already imported.';
    }

    return Material(
      elevation: 8,
      color: theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hint != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    hint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              FilledButton.icon(
                onPressed: state.canImport
                    ? () => context.read<ExpenseImportBloc>().add(
                        const ExpenseImportConfirmed(),
                      )
                    : null,
                icon: state.isImporting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(
                  state.isImporting
                      ? 'Importing…'
                      : 'Import $count expense${count == 1 ? '' : 's'}',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: AppTheme.primaryOnColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowTile extends StatelessWidget {
  final ExpenseImportRow row;
  final String category;
  final bool alreadyImported;

  const _RowTile({
    required this.row,
    required this.category,
    required this.alreadyImported,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = DateFormat.yMMMd().format(row.date);
    final when = row.time == null
        ? date
        : '$date, ${row.time!.substring(0, 5)}';
    return Opacity(
      opacity: alreadyImported ? 0.5 : 1,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          dense: true,
          title: Text(
            category,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            [
              'Row ${row.rowNumber}',
              when,
              if (row.description.isNotEmpty) row.description,
            ].join(' • '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${row.amount} ${row.currency}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (alreadyImported)
                Text(
                  'Already imported',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppTheme.warning,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorTile extends StatelessWidget {
  final ExpenseImportRowError error;

  const _ErrorTile({required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: Text(
              'Row ${error.rowNumber}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppTheme.error,
              ),
            ),
          ),
          Expanded(child: Text(error.message)),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Result
// -----------------------------------------------------------------------------

class _ResultView extends StatelessWidget {
  final ExpenseImportSuccess state;

  const _ResultView({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final r = state.result;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(Icons.check_circle, size: 64, color: AppTheme.success),
        const SizedBox(height: 12),
        Text(
          'Import complete',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          state.fileName,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 20),
        _StatsGrid(
          stats: [
            _Stat(
              'Imported expenses',
              '${r.imported}',
              color: AppTheme.success,
            ),
            _Stat(
              'Skipped duplicates',
              '${r.skippedDuplicates}',
              color: r.skippedDuplicates > 0 ? AppTheme.warning : null,
            ),
            _Stat(
              'New categories',
              '${r.createdCategories.length}',
              color: AppTheme.info,
            ),
            _Stat(
              'Failed rows',
              '${r.failedRows}',
              color: r.failedRows > 0 ? AppTheme.error : null,
            ),
          ],
        ),
        if (r.createdCategories.isNotEmpty) ...[
          const SizedBox(height: 16),
          _Section(
            title: 'Categories created',
            child: _ChipWrap(
              labels: r.createdCategories,
              color: AppTheme.info,
              icon: Icons.add,
              emptyText: '',
            ),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: AppTheme.primaryOnColor,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: const Text('Done'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () =>
              context.read<ExpenseImportBloc>().add(const ExpenseImportReset()),
          child: const Text('Import another file'),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Shared building blocks
// -----------------------------------------------------------------------------

class _CenteredMessage extends StatelessWidget {
  final IconData? icon;
  final Color? iconColor;
  final String title;
  final String? message;
  final bool busy;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _CenteredMessage({
    required this.icon,
    required this.title,
    this.iconColor,
    this.message,
    this.busy = false,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (busy) const CircularProgressIndicator(),
            if (icon != null) Icon(icon, size: 48, color: iconColor),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(message!, textAlign: TextAlign.center),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 20),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: AppTheme.primaryOnColor,
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat {
  final String label;
  final String value;
  final Color? color;

  const _Stat(this.label, this.value, {this.color});
}

class _StatsGrid extends StatelessWidget {
  final List<_Stat> stats;

  const _StatsGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 640 ? 3 : 2;
        const spacing = 10.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: stats
              .map(
                (s) => SizedBox(
                  width: width,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (s.color ?? theme.colorScheme.onSurface)
                          .withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.label, style: theme.textTheme.bodySmall),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            s.value,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: s.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  final Color? color;

  const _SectionHeader(this.text, {this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const _Section({required this.title, this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(subtitle!, style: theme.textTheme.bodySmall),
            ),
          child,
        ],
      ),
    );
  }
}

class _ChipWrap extends StatelessWidget {
  final List<String> labels;
  final Color color;
  final IconData? icon;
  final String emptyText;

  const _ChipWrap({
    required this.labels,
    required this.color,
    required this.emptyText,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    if (labels.isEmpty) {
      return Text(emptyText, style: Theme.of(context).textTheme.bodySmall);
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: labels
          .map(
            (l) => Chip(
              avatar: icon == null ? null : Icon(icon, size: 16, color: color),
              label: Text(l),
              backgroundColor: color.withValues(alpha: 0.12),
              side: BorderSide.none,
              visualDensity: VisualDensity.compact,
            ),
          )
          .toList(),
    );
  }
}

class _Banner extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String text;

  const _Banner({required this.color, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
