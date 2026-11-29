import 'package:bizos/features/personal_expense/domain/entities/expense_import_entities.dart';
import 'package:bizos/features/personal_expense/domain/services/expense_csv_parser.dart';

class ParseExpenseCsvUseCase {
  final ExpenseCsvParser parser;

  ParseExpenseCsvUseCase({ExpenseCsvParser? parser})
    : parser = parser ?? ExpenseCsvParser();

  ExpenseCsvParseResult execute(
    List<int> bytes, {
    required String accountCurrency,
    CsvDateOrder? dateOrder,
  }) {
    return parser.parse(
      parser.decode(bytes),
      accountCurrency: accountCurrency,
      dateOrder: dateOrder,
    );
  }
}
