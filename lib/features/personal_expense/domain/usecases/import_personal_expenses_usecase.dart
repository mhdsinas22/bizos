import 'package:bizos/features/personal_expense/domain/entities/expense_import_entities.dart';
import 'package:bizos/features/personal_expense/domain/repository/personal_expense_import_repository.dart';

class ImportPersonalExpensesUseCase {
  final PersonalExpenseImportRepository repository;

  ImportPersonalExpensesUseCase({required this.repository});

  /// Refuses to run when any row has a currency mismatch: the file must be
  /// fixed first so nothing is imported in the wrong currency.
  Future<ExpenseImportResult> execute(ExpenseCsvParseResult parsed) {
    if (parsed.hasCurrencyMismatch) {
      throw ExpenseImportException(
        'Import blocked: ${parsed.currencyMismatchRows.length} row(s) are not '
        'in your account currency ${parsed.accountCurrency}.',
      );
    }
    if (parsed.validRows.isEmpty) {
      throw const ExpenseImportException('There are no valid rows to import.');
    }
    return repository.importExpenses(
      parsed.validRows,
      failedRows: parsed.errors.length,
    );
  }
}
