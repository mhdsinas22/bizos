import 'package:bizos/features/personal_expense/domain/entities/expense_import_entities.dart';
import 'package:equatable/equatable.dart';

abstract class ExpenseImportState extends Equatable {
  const ExpenseImportState();

  @override
  List<Object?> get props => [];
}

class ExpenseImportInitial extends ExpenseImportState {
  const ExpenseImportInitial();
}

class ExpenseImportProcessing extends ExpenseImportState {
  final String message;

  const ExpenseImportProcessing(this.message);

  @override
  List<Object?> get props => [message];
}

class ExpenseImportPreviewReady extends ExpenseImportState {
  final String fileName;
  final ExpenseCsvParseResult parsed;

  /// Null when the file has no valid rows (nothing to ask the server about).
  final ExpenseImportPreview? preview;
  final bool isImporting;

  /// Error from a failed import attempt, shown above the preview.
  final String? importError;

  const ExpenseImportPreviewReady({
    required this.fileName,
    required this.parsed,
    required this.preview,
    this.isImporting = false,
    this.importError,
  });

  /// Import is allowed only when there is something new to import and no
  /// row is in a foreign currency.
  bool get canImport =>
      !isImporting &&
      !parsed.hasCurrencyMismatch &&
      preview != null &&
      preview!.rowsToImport > 0;

  ExpenseImportPreviewReady copyWith({
    bool? isImporting,
    String? importError,
    bool clearError = false,
  }) {
    return ExpenseImportPreviewReady(
      fileName: fileName,
      parsed: parsed,
      preview: preview,
      isImporting: isImporting ?? this.isImporting,
      importError: clearError ? null : (importError ?? this.importError),
    );
  }

  @override
  List<Object?> get props => [
    fileName,
    parsed,
    preview,
    isImporting,
    importError,
  ];
}

class ExpenseImportSuccess extends ExpenseImportState {
  final String fileName;
  final ExpenseImportResult result;

  const ExpenseImportSuccess({required this.fileName, required this.result});

  @override
  List<Object?> get props => [fileName, result];
}

class ExpenseImportFailure extends ExpenseImportState {
  final String message;

  const ExpenseImportFailure(this.message);

  @override
  List<Object?> get props => [message];
}
