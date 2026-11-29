import 'package:bizos/features/personal_expense/domain/entities/expense_import_entities.dart';
import 'package:bizos/features/personal_expense/domain/usecases/import_personal_expenses_usecase.dart';
import 'package:bizos/features/personal_expense/domain/usecases/parse_expense_csv_usecase.dart';
import 'package:bizos/features/personal_expense/domain/usecases/preview_expense_import_usecase.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/expense_import_event.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/expense_import_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExpenseImportBloc extends Bloc<ExpenseImportEvent, ExpenseImportState> {
  final ParseExpenseCsvUseCase parseUseCase;
  final PreviewExpenseImportUseCase previewUseCase;
  final ImportPersonalExpensesUseCase importUseCase;

  List<int>? _bytes;
  String _fileName = '';
  String? _accountCurrency;

  ExpenseImportBloc({
    required this.parseUseCase,
    required this.previewUseCase,
    required this.importUseCase,
  }) : super(const ExpenseImportInitial()) {
    on<ExpenseCsvFileSelected>(_onFileSelected);
    on<ExpenseImportDateOrderChanged>(_onDateOrderChanged);
    on<ExpenseImportConfirmed>(_onConfirmed);
    on<ExpenseImportReset>(_onReset);
  }

  Future<void> _onFileSelected(
    ExpenseCsvFileSelected event,
    Emitter<ExpenseImportState> emit,
  ) async {
    _bytes = event.bytes;
    _fileName = event.fileName;
    await _buildPreview(emit, dateOrder: null);
  }

  Future<void> _onDateOrderChanged(
    ExpenseImportDateOrderChanged event,
    Emitter<ExpenseImportState> emit,
  ) async {
    if (_bytes == null) return;
    await _buildPreview(emit, dateOrder: event.dateOrder);
  }

  Future<void> _buildPreview(
    Emitter<ExpenseImportState> emit, {
    required CsvDateOrder? dateOrder,
  }) async {
    emit(const ExpenseImportProcessing('Reading and validating your file…'));
    try {
      _accountCurrency ??= await previewUseCase.accountCurrency();
      final parsed = parseUseCase.execute(
        _bytes!,
        accountCurrency: _accountCurrency!,
        dateOrder: dateOrder,
      );

      ExpenseImportPreview? preview;
      if (parsed.validRows.isNotEmpty) {
        emit(const ExpenseImportProcessing('Checking categories and duplicates…'));
        preview = await previewUseCase.execute(parsed.validRows);
      }

      emit(
        ExpenseImportPreviewReady(
          fileName: _fileName,
          parsed: parsed,
          preview: preview,
        ),
      );
    } catch (e) {
      emit(ExpenseImportFailure(_message(e)));
    }
  }

  Future<void> _onConfirmed(
    ExpenseImportConfirmed event,
    Emitter<ExpenseImportState> emit,
  ) async {
    final current = state;
    if (current is! ExpenseImportPreviewReady || !current.canImport) return;

    emit(current.copyWith(isImporting: true, clearError: true));
    try {
      final result = await importUseCase.execute(current.parsed);
      emit(ExpenseImportSuccess(fileName: _fileName, result: result));
    } catch (e) {
      emit(current.copyWith(isImporting: false, importError: _message(e)));
    }
  }

  void _onReset(ExpenseImportReset event, Emitter<ExpenseImportState> emit) {
    _bytes = null;
    _fileName = '';
    emit(const ExpenseImportInitial());
  }

  String _message(Object e) {
    if (e is ExpenseCsvFormatException) return e.message;
    if (e is ExpenseImportException) return e.message;
    return 'Something went wrong while reading the file. Please check that it '
        'is a valid CSV.';
  }
}
