import 'package:bizos/features/personal_expense/domain/entities/expense_import_entities.dart';
import 'package:bizos/features/personal_expense/domain/repository/personal_expense_import_repository.dart';

class PreviewExpenseImportUseCase {
  final PersonalExpenseImportRepository repository;

  PreviewExpenseImportUseCase({required this.repository});

  Future<String> accountCurrency() => repository.getAccountCurrency();

  Future<ExpenseImportPreview> execute(List<ExpenseImportRow> rows) =>
      repository.previewImport(rows);
}
