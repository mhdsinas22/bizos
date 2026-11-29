import 'package:bizos/features/personal_expense/domain/entities/expense_import_entities.dart';
import 'package:equatable/equatable.dart';

abstract class ExpenseImportEvent extends Equatable {
  const ExpenseImportEvent();

  @override
  List<Object?> get props => [];
}

/// The user picked a CSV file. Triggers parsing, validation and server preview.
class ExpenseCsvFileSelected extends ExpenseImportEvent {
  final List<int> bytes;
  final String fileName;

  const ExpenseCsvFileSelected({required this.bytes, required this.fileName});

  @override
  List<Object?> get props => [fileName, bytes.length];
}

/// The user chose how numeric dates (e.g. 03/04/2024) should be read.
class ExpenseImportDateOrderChanged extends ExpenseImportEvent {
  final CsvDateOrder dateOrder;

  const ExpenseImportDateOrderChanged(this.dateOrder);

  @override
  List<Object?> get props => [dateOrder];
}

class ExpenseImportConfirmed extends ExpenseImportEvent {
  const ExpenseImportConfirmed();
}

class ExpenseImportReset extends ExpenseImportEvent {
  const ExpenseImportReset();
}
