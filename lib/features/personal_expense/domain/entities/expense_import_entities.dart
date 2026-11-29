import 'package:equatable/equatable.dart';

/// Date layouts the CSV parser can be told to use for numeric dates such as
/// `05/03/2024`. ISO (`2024-03-05`) and month-name dates are always accepted.
enum CsvDateOrder {
  /// 05/03/2024 → 5 March 2024
  dayMonthYear,

  /// 05/03/2024 → May 3 2024
  monthDayYear,
}

/// One validated CSV row, ready to be sent to the backend.
class ExpenseImportRow extends Equatable {
  /// Spreadsheet row number (header is row 1).
  final int rowNumber;
  final DateTime date;

  /// Canonical `HH:mm:ss`, or null when the CSV has no time.
  final String? time;
  final String category;

  /// Canonical decimal string (no grouping), e.g. `1234.50`. Kept as a string
  /// so the exact value reaches Postgres `numeric` without float rounding.
  final String amount;
  final String currency;
  final String description;

  const ExpenseImportRow({
    required this.rowNumber,
    required this.date,
    required this.time,
    required this.category,
    required this.amount,
    required this.currency,
    required this.description,
  });

  double get amountValue => double.tryParse(amount) ?? 0;

  @override
  List<Object?> get props => [
    rowNumber,
    date,
    time,
    category,
    amount,
    currency,
    description,
  ];
}

class ExpenseImportRowError extends Equatable {
  final int rowNumber;
  final String message;

  const ExpenseImportRowError(this.rowNumber, this.message);

  @override
  List<Object?> get props => [rowNumber, message];
}

/// Result of reading + validating a CSV file on the device.
class ExpenseCsvParseResult extends Equatable {
  final int totalRows;
  final List<ExpenseImportRow> validRows;
  final List<ExpenseImportRowError> errors;

  /// Rows rejected only because their currency differs from the account's.
  /// Any value here blocks the whole import.
  final List<int> currencyMismatchRows;
  final Set<String> foundCurrencies;
  final String accountCurrency;
  final CsvDateOrder dateOrder;

  /// True when numeric dates could be read either way (e.g. 03/04/2024) and
  /// the user should confirm the layout.
  final bool dateOrderAmbiguous;

  /// Groups of row numbers whose content is identical within this file.
  final List<List<int>> identicalRowGroups;

  const ExpenseCsvParseResult({
    required this.totalRows,
    required this.validRows,
    required this.errors,
    required this.currencyMismatchRows,
    required this.foundCurrencies,
    required this.accountCurrency,
    required this.dateOrder,
    required this.dateOrderAmbiguous,
    required this.identicalRowGroups,
  });

  bool get hasCurrencyMismatch => currencyMismatchRows.isNotEmpty;

  @override
  List<Object?> get props => [
    totalRows,
    validRows,
    errors,
    currencyMismatchRows,
    foundCurrencies,
    accountCurrency,
    dateOrder,
    dateOrderAmbiguous,
    identicalRowGroups,
  ];
}

/// Server-side dry-run answer: what an import would do right now.
class ExpenseImportPreview extends Equatable {
  final int rowsToImport;
  final List<int> alreadyImportedRows;
  final List<String> existingCategories;
  final List<String> newCategories;
  final double totalAmount;

  /// Resolved category per row number (existing name, or the name to create).
  final Map<int, String> resolvedCategories;

  const ExpenseImportPreview({
    required this.rowsToImport,
    required this.alreadyImportedRows,
    required this.existingCategories,
    required this.newCategories,
    required this.totalAmount,
    required this.resolvedCategories,
  });

  @override
  List<Object?> get props => [
    rowsToImport,
    alreadyImportedRows,
    existingCategories,
    newCategories,
    totalAmount,
    resolvedCategories,
  ];
}

class ExpenseImportResult extends Equatable {
  final int imported;
  final int skippedDuplicates;
  final List<String> createdCategories;
  final int failedRows;

  const ExpenseImportResult({
    required this.imported,
    required this.skippedDuplicates,
    required this.createdCategories,
    required this.failedRows,
  });

  @override
  List<Object?> get props => [
    imported,
    skippedDuplicates,
    createdCategories,
    failedRows,
  ];
}

/// A problem that stops the whole file from being processed
/// (unreadable file, missing columns, empty file, too many rows…).
class ExpenseCsvFormatException implements Exception {
  final String message;
  const ExpenseCsvFormatException(this.message);

  @override
  String toString() => message;
}

/// Backend / network failure with a user-readable message.
class ExpenseImportException implements Exception {
  final String message;
  const ExpenseImportException(this.message);

  @override
  String toString() => message;
}
