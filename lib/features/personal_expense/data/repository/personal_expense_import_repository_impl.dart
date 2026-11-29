import 'package:bizos/features/personal_expense/data/datasource/personal_expense_import_remote_datasource.dart';
import 'package:bizos/features/personal_expense/domain/entities/expense_import_entities.dart';
import 'package:bizos/features/personal_expense/domain/repository/personal_expense_import_repository.dart';

class PersonalExpenseImportRepositoryImpl
    implements PersonalExpenseImportRepository {
  final PersonalExpenseImportRemoteDatasource remoteDataSource;

  PersonalExpenseImportRepositoryImpl({required this.remoteDataSource});

  @override
  Future<String> getAccountCurrency() => remoteDataSource.getAccountCurrency();

  @override
  Future<ExpenseImportPreview> previewImport(List<ExpenseImportRow> rows) =>
      remoteDataSource.previewImport(rows);

  @override
  Future<ExpenseImportResult> importExpenses(
    List<ExpenseImportRow> rows, {
    required int failedRows,
  }) => remoteDataSource.importExpenses(rows, failedRows: failedRows);
}
