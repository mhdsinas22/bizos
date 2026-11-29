import 'package:bizos/features/personal_expense/domain/entities/expense_import_entities.dart';

abstract class PersonalExpenseImportRepository {
  /// Currency configured on the signed-in user's profile (e.g. `INR`).
  Future<String> getAccountCurrency();

  /// Server dry run: category matching and already-imported detection,
  /// without writing anything.
  Future<ExpenseImportPreview> previewImport(List<ExpenseImportRow> rows);

  /// Imports [rows] atomically. Rows imported before are skipped.
  Future<ExpenseImportResult> importExpenses(
    List<ExpenseImportRow> rows, {
    required int failedRows,
  });
}
