import 'dart:convert';

import 'package:bizos/features/personal_expense/domain/entities/expense_import_entities.dart';
import 'package:intl/intl.dart';

/// Reads a personal-expense CSV and validates every row.
///
/// Pure Dart: no Flutter, no network. Category matching and duplicate
/// detection against stored data happen on the server (dry-run RPC); this
/// class only guarantees each row is well-formed and in the account currency.
class ExpenseCsvParser {
  static const int maxRows = 5000;
  static const int maxCategoryLength = 100;
  static const int maxDescriptionLength = 2000;

  static const Map<String, List<String>> _headerAliases = {
    'date': ['date', 'expense date', 'expense_date', 'transaction date'],
    'time': ['time', 'expense time', 'expense_time', 'transaction time'],
    'category': ['category', 'category name', 'expense category'],
    'amount': ['amount', 'expense amount', 'value'],
    'currency': ['currency', 'currency code', 'currency_code'],
    'description': [
      'description',
      'note',
      'notes',
      'details',
      'remarks',
      'memo',
    ],
  };
  static const List<String> _requiredColumns = [
    'date',
    'category',
    'amount',
    'currency',
  ];

  static final RegExp _isoDate = RegExp(r'^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})$');
  static final RegExp _numericDate = RegExp(
    r'^(\d{1,2})[-/.](\d{1,2})[-/.](\d{2,4})$',
  );
  static final RegExp _dateWithTime = RegExp(
    r'^(.+?)(?:T|\s+)(\d{1,2}:\d{2}(?::\d{2})?(?:\.\d+)?(?:\s*[AaPp]\.?[Mm]\.?)?)(?:Z|[+-]\d{2}:?\d{2})?$',
  );
  static final RegExp _time = RegExp(
    r'^(\d{1,2}):(\d{2})(?::(\d{2}))?(?:\.\d+)?\s*([AaPp])?\.?(?:[Mm]\.?)?$',
  );
  static final RegExp _hourOnly = RegExp(r'^(\d{1,2})\s*([AaPp])\.?[Mm]\.?$');
  static final RegExp _plainAmount = RegExp(r'^\d*(\.\d+)?$');
  static final RegExp _groupedAmount = RegExp(r'^\d{1,3}(,\d{3})+(\.\d+)?$');
  static final RegExp _currencyCode = RegExp(r'^[A-Z]{3}$');
  static final List<DateFormat> _namedMonthFormats = [
    'd MMM yyyy',
    'd-MMM-yyyy',
    'd MMMM yyyy',
    'MMM d, yyyy',
    'MMMM d, yyyy',
    'MMM d yyyy',
    'MMMM d yyyy',
  ].map((p) => DateFormat(p, 'en_US')).toList();

  /// Decodes raw file bytes (UTF-8 with or without BOM, Latin-1 fallback).
  String decode(List<int> bytes) {
    String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      text = latin1.decode(bytes);
    }
    if (text.startsWith('﻿')) text = text.substring(1);
    return text;
  }

  ExpenseCsvParseResult parse(
    String content, {
    required String accountCurrency,
    CsvDateOrder? dateOrder,
  }) {
    final account = accountCurrency.trim().toUpperCase();
    if (content.trim().isEmpty) {
      throw const ExpenseCsvFormatException('The selected CSV file is empty.');
    }

    final records = _tokenize(content, _detectDelimiter(content));
    if (records.isEmpty) {
      throw const ExpenseCsvFormatException('The selected CSV file is empty.');
    }

    final columns = _mapHeader(records.first);
    final headerWidth = records.first.length;

    // Data records with their spreadsheet row number (header = row 1).
    final data = <MapEntry<int, List<String>>>[];
    for (var i = 1; i < records.length; i++) {
      final cells = records[i];
      if (cells.every((c) => c.trim().isEmpty)) continue;
      data.add(MapEntry(i + 1, cells));
    }
    if (data.isEmpty) {
      throw const ExpenseCsvFormatException(
        'The CSV file has a header but no expense rows.',
      );
    }
    if (data.length > maxRows) {
      throw ExpenseCsvFormatException(
        'The CSV has ${data.length} rows. A single import is limited to '
        '$maxRows rows — please split the file.',
      );
    }

    String cell(List<String> cells, String key) {
      final index = columns[key];
      if (index == null || index >= cells.length) return '';
      return cells[index];
    }

    final detection = _detectDateOrder(
      data.map((e) => cell(e.value, 'date')).toList(),
    );
    final order = dateOrder ?? detection.order;

    final valid = <ExpenseImportRow>[];
    final errors = <ExpenseImportRowError>[];
    final mismatchRows = <int>[];
    final currencies = <String>{};

    for (final entry in data) {
      final rowNo = entry.key;
      final cells = entry.value;
      final rowErrors = <String>[];

      if (cells.length > headerWidth) {
        rowErrors.add(
          'Row has ${cells.length} values but the header has $headerWidth. '
          'Wrap text that contains the separator in double quotes.',
        );
      }

      // Date (may also carry a time, e.g. "2024-03-05 14:30")
      DateTime? date;
      String? timeFromDate;
      final rawDate = cell(cells, 'date').trim();
      if (rawDate.isEmpty) {
        rowErrors.add('Date is missing.');
      } else {
        final parsed = _parseDate(rawDate, order);
        if (parsed.error != null) {
          rowErrors.add(parsed.error!);
        } else {
          date = parsed.date;
          timeFromDate = parsed.time;
        }
      }

      // Time
      String? time;
      final rawTime = cell(cells, 'time').trim();
      if (rawTime.isNotEmpty) {
        time = _parseTime(rawTime);
        if (time == null) {
          rowErrors.add('Invalid time "$rawTime". Use HH:mm, HH:mm:ss or h:mm AM/PM.');
        }
      } else {
        time = timeFromDate;
      }

      // Category
      final category = normalizeCategory(cell(cells, 'category'));
      if (category.isEmpty) {
        rowErrors.add('Category is missing.');
      } else if (category.length > maxCategoryLength) {
        rowErrors.add('Category is longer than $maxCategoryLength characters.');
      }

      // Amount
      final amountResult = _parseAmount(cell(cells, 'amount'));
      if (amountResult.error != null) rowErrors.add(amountResult.error!);

      // Currency
      final currency = cell(cells, 'currency').trim().toUpperCase();
      var currencyMismatch = false;
      if (currency.isEmpty) {
        rowErrors.add('Currency is missing.');
      } else if (!_currencyCode.hasMatch(currency)) {
        rowErrors.add(
          'Invalid currency "$currency". Use a 3-letter code such as $account.',
        );
      } else {
        currencies.add(currency);
        if (currency != account) {
          currencyMismatch = true;
          rowErrors.add(
            'Currency $currency does not match your account currency $account.',
          );
        }
      }

      // Description
      final description = cell(cells, 'description').trim();
      if (description.length > maxDescriptionLength) {
        rowErrors.add(
          'Description is longer than $maxDescriptionLength characters.',
        );
      }

      if (rowErrors.isEmpty) {
        valid.add(
          ExpenseImportRow(
            rowNumber: rowNo,
            date: date!,
            time: time,
            category: category,
            amount: amountResult.value!,
            currency: currency,
            description: description,
          ),
        );
      } else {
        if (currencyMismatch) mismatchRows.add(rowNo);
        errors.add(ExpenseImportRowError(rowNo, rowErrors.join(' ')));
      }
    }

    return ExpenseCsvParseResult(
      totalRows: data.length,
      validRows: valid,
      errors: errors,
      currencyMismatchRows: mismatchRows,
      foundCurrencies: currencies,
      accountCurrency: account,
      dateOrder: order,
      dateOrderAmbiguous: dateOrder == null && detection.ambiguous,
      identicalRowGroups: _identicalGroups(valid),
    );
  }

  /// Trims and collapses inner whitespace. Matches the server's normalisation.
  static String normalizeCategory(String raw) =>
      raw.trim().replaceAll(RegExp(r'\s+'), ' ');

  // ---------------------------------------------------------------------------
  // CSV tokenising (RFC 4180: quoted fields, escaped quotes, embedded newlines)
  // ---------------------------------------------------------------------------

  String _detectDelimiter(String content) {
    final firstLine = content.split(RegExp(r'\r?\n')).first;
    var best = ',';
    var bestCount = 0;
    for (final d in [',', ';', '\t']) {
      final count = d.allMatches(firstLine).length;
      if (count > bestCount) {
        best = d;
        bestCount = count;
      }
    }
    return best;
  }

  List<List<String>> _tokenize(String input, String delimiter) {
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    var inQuotes = false;
    var i = 0;

    while (i < input.length) {
      final ch = input[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < input.length && input[i + 1] == '"') {
            field.write('"');
            i += 2;
            continue;
          }
          inQuotes = false;
        } else {
          field.write(ch);
        }
        i++;
        continue;
      }

      if (ch == '"' && field.toString().trim().isEmpty) {
        field.clear();
        inQuotes = true;
      } else if (ch == delimiter) {
        row.add(field.toString());
        field.clear();
      } else if (ch == '\r' || ch == '\n') {
        row.add(field.toString());
        field.clear();
        rows.add(row);
        row = <String>[];
        if (ch == '\r' && i + 1 < input.length && input[i + 1] == '\n') i++;
      } else {
        field.write(ch);
      }
      i++;
    }

    if (inQuotes) {
      throw const ExpenseCsvFormatException(
        'Invalid CSV format: a quoted value is never closed.',
      );
    }
    if (field.isNotEmpty || row.isNotEmpty) {
      row.add(field.toString());
      rows.add(row);
    }
    return rows;
  }

  Map<String, int> _mapHeader(List<String> header) {
    final normalized = header
        .map((h) => h.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' '))
        .toList();
    final columns = <String, int>{};
    _headerAliases.forEach((key, aliases) {
      for (var i = 0; i < normalized.length; i++) {
        if (aliases.contains(normalized[i])) {
          columns[key] = i;
          break;
        }
      }
    });

    final missing = _requiredColumns
        .where((c) => !columns.containsKey(c))
        .map((c) => c[0].toUpperCase() + c.substring(1))
        .toList();
    if (missing.isNotEmpty) {
      throw ExpenseCsvFormatException(
        'Missing required column${missing.length > 1 ? 's' : ''}: '
        '${missing.join(', ')}. Expected columns: Date, Time, Category, '
        'Amount, Currency, Description.',
      );
    }
    return columns;
  }

  // ---------------------------------------------------------------------------
  // Dates & times
  // ---------------------------------------------------------------------------

  ({CsvDateOrder order, bool ambiguous}) _detectDateOrder(List<String> raw) {
    var dayFirstEvidence = false;
    var monthFirstEvidence = false;
    var anyAmbiguous = false;
    for (final value in raw) {
      var v = value.trim();
      final withTime = _dateWithTime.firstMatch(v);
      if (withTime != null) v = withTime.group(1)!.trim();
      final m = _numericDate.firstMatch(v);
      if (m == null) continue;
      final a = int.parse(m.group(1)!);
      final b = int.parse(m.group(2)!);
      if (a > 12 && b <= 12) dayFirstEvidence = true;
      if (b > 12 && a <= 12) monthFirstEvidence = true;
      if (a <= 12 && b <= 12 && a != b) anyAmbiguous = true;
    }
    if (monthFirstEvidence && !dayFirstEvidence) {
      return (order: CsvDateOrder.monthDayYear, ambiguous: false);
    }
    return (
      order: CsvDateOrder.dayMonthYear,
      ambiguous: anyAmbiguous && !dayFirstEvidence && !monthFirstEvidence,
    );
  }

  ({DateTime? date, String? time, String? error}) _parseDate(
    String raw,
    CsvDateOrder order,
  ) {
    var value = raw;
    String? time;
    final withTime = _dateWithTime.firstMatch(raw);
    if (withTime != null) {
      final parsedTime = _parseTime(withTime.group(2)!.trim());
      if (parsedTime != null) {
        value = withTime.group(1)!.trim();
        time = parsedTime;
      }
    }

    DateTime? build(int y, int m, int d) {
      if (m < 1 || m > 12 || d < 1 || d > 31) return null;
      final dt = DateTime(y, m, d);
      return (dt.year == y && dt.month == m && dt.day == d) ? dt : null;
    }

    final invalid = 'Invalid date "$raw".';

    final iso = _isoDate.firstMatch(value);
    if (iso != null) {
      final dt = build(
        int.parse(iso.group(1)!),
        int.parse(iso.group(2)!),
        int.parse(iso.group(3)!),
      );
      return dt == null
          ? (date: null, time: null, error: invalid)
          : (date: dt, time: time, error: null);
    }

    final numeric = _numericDate.firstMatch(value);
    if (numeric != null) {
      if (numeric.group(3)!.length != 4) {
        return (
          date: null,
          time: null,
          error: 'Invalid date "$raw". Use a 4-digit year.',
        );
      }
      final a = int.parse(numeric.group(1)!);
      final b = int.parse(numeric.group(2)!);
      final y = int.parse(numeric.group(3)!);
      final dt = order == CsvDateOrder.dayMonthYear
          ? build(y, b, a)
          : build(y, a, b);
      final layout = order == CsvDateOrder.dayMonthYear
          ? 'DD/MM/YYYY'
          : 'MM/DD/YYYY';
      return dt == null
          ? (date: null, time: null, error: '$invalid Expected $layout.')
          : (date: dt, time: time, error: null);
    }

    for (final format in _namedMonthFormats) {
      try {
        final dt = format.parseStrict(value);
        return (
          date: DateTime(dt.year, dt.month, dt.day),
          time: time,
          error: null,
        );
      } on FormatException {
        // try next layout
      }
    }
    return (date: null, time: null, error: invalid);
  }

  /// Returns canonical `HH:mm:ss`, or null when [raw] is not a valid time.
  String? _parseTime(String raw) {
    int hour;
    int minute;
    var second = 0;
    String? meridiem;

    final m = _time.firstMatch(raw);
    final h = m == null ? _hourOnly.firstMatch(raw) : null;
    if (m != null) {
      hour = int.parse(m.group(1)!);
      minute = int.parse(m.group(2)!);
      second = m.group(3) != null ? int.parse(m.group(3)!) : 0;
      meridiem = m.group(4)?.toLowerCase();
    } else if (h != null) {
      hour = int.parse(h.group(1)!);
      minute = 0;
      meridiem = h.group(2)!.toLowerCase();
    } else {
      return null;
    }

    if (minute > 59 || second > 59) return null;
    if (meridiem != null) {
      if (hour < 1 || hour > 12) return null;
      if (meridiem == 'a' && hour == 12) hour = 0;
      if (meridiem == 'p' && hour != 12) hour += 12;
    } else if (hour > 23) {
      return null;
    }
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(hour)}:${two(minute)}:${two(second)}';
  }

  // ---------------------------------------------------------------------------
  // Amounts
  // ---------------------------------------------------------------------------

  ({String? value, String? error}) _parseAmount(String raw) {
    final value = raw.trim().replaceAll(' ', '');
    if (value.isEmpty) return (value: null, error: 'Amount is missing.');
    if (value.startsWith('-') || value.startsWith('(')) {
      return (value: null, error: 'Amount must be greater than zero.');
    }

    String digits;
    if (_groupedAmount.hasMatch(value)) {
      digits = value.replaceAll(',', '');
    } else if (_plainAmount.hasMatch(value) && value != '.') {
      digits = value;
    } else {
      return (
        value: null,
        error: 'Invalid amount "$raw". Use numbers only, e.g. 1250.50.',
      );
    }

    var parts = digits.split('.');
    var whole = parts[0].replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (whole.isEmpty) whole = '0';
    final fraction = parts.length > 1 ? parts[1] : null;

    if (whole.length > 12) {
      return (value: null, error: 'Amount "$raw" is too large.');
    }
    if (fraction != null && fraction.length > 6) {
      return (value: null, error: 'Amount "$raw" has too many decimal places.');
    }
    final canonical = fraction == null ? whole : '$whole.$fraction';
    if ((double.tryParse(canonical) ?? 0) <= 0) {
      return (value: null, error: 'Amount must be greater than zero.');
    }
    return (value: canonical, error: null);
  }

  // ---------------------------------------------------------------------------
  // In-file duplicates (same content as the server's idempotency hash)
  // ---------------------------------------------------------------------------

  List<List<int>> _identicalGroups(List<ExpenseImportRow> rows) {
    final groups = <String, List<int>>{};
    for (final r in rows) {
      final key = [
        DateFormat('yyyy-MM-dd').format(r.date),
        r.time ?? '',
        r.category.toLowerCase(),
        _trimScale(r.amount),
        r.currency,
        r.description,
      ].join('|');
      groups.putIfAbsent(key, () => []).add(r.rowNumber);
    }
    return groups.values.where((g) => g.length > 1).toList();
  }

  String _trimScale(String amount) {
    if (!amount.contains('.')) return amount;
    var v = amount.replaceFirst(RegExp(r'0+$'), '');
    if (v.endsWith('.')) v = v.substring(0, v.length - 1);
    return v;
  }
}
