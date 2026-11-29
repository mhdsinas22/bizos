import 'dart:convert';

import 'package:bizos/features/personal_expense/domain/entities/expense_import_entities.dart';
import 'package:bizos/features/personal_expense/domain/services/expense_csv_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final parser = ExpenseCsvParser();

  ExpenseCsvParseResult parse(String csv, {CsvDateOrder? order}) =>
      parser.parse(csv, accountCurrency: 'INR', dateOrder: order);

  group('ExpenseCsvParser', () {
    test('preserves date, time, amount, currency, description exactly', () {
      final r = parse(
        'Date,Time,Category,Amount,Currency,Description\n'
        '2023-01-15,08:30,Food,120.50,INR,Breakfast\n'
        '2022-12-31,23:59:59,  travel ,"1,500",inr,"Train, NYE ""late"""\n'
        '2024-02-29,,Gaming,999.99,INR,\n',
      );
      expect(r.errors, isEmpty);
      expect(r.totalRows, 3);
      final a = r.validRows[0];
      expect(a.rowNumber, 2);
      expect(a.date, DateTime(2023, 1, 15));
      expect(a.time, '08:30:00');
      expect(a.amount, '120.50');
      expect(a.currency, 'INR');
      expect(a.description, 'Breakfast');
      final b = r.validRows[1];
      expect(b.date, DateTime(2022, 12, 31));
      expect(b.time, '23:59:59');
      expect(b.category, 'travel');
      expect(b.amount, '1500');
      expect(b.description, 'Train, NYE "late"');
      final c = r.validRows[2];
      expect(c.date, DateTime(2024, 2, 29));
      expect(c.time, isNull);
    });

    test('BOM, CRLF, semicolon delimiter and header aliases', () {
      final bytes = utf8.encode(
        '﻿date;TIME;category;amount;currency code;Notes\r\n'
        '05/03/2024;2:15 PM;Fuel;500;INR;Petrol\r\n',
      );
      final r = parser.parse(parser.decode(bytes), accountCurrency: 'INR');
      expect(r.errors, isEmpty);
      expect(r.validRows.single.time, '14:15:00');
      expect(r.validRows.single.description, 'Petrol');
    });

    test('detects day-first and month-first numeric dates', () {
      final dmy = parse(
        'Date,Category,Amount,Currency\n25/03/2024,Food,1,INR\n03/04/2024,Food,1,INR\n',
      );
      expect(dmy.dateOrder, CsvDateOrder.dayMonthYear);
      expect(dmy.dateOrderAmbiguous, isFalse);
      expect(dmy.validRows[1].date, DateTime(2024, 4, 3));

      final mdy = parse(
        'Date,Category,Amount,Currency\n03/25/2024,Food,1,INR\n03/04/2024,Food,1,INR\n',
      );
      expect(mdy.dateOrder, CsvDateOrder.monthDayYear);
      expect(mdy.validRows[1].date, DateTime(2024, 3, 4));

      final ambiguous = parse(
        'Date,Category,Amount,Currency\n03/04/2024,Food,1,INR\n',
      );
      expect(ambiguous.dateOrderAmbiguous, isTrue);
      final forced = parse(
        'Date,Category,Amount,Currency\n03/04/2024,Food,1,INR\n',
        order: CsvDateOrder.monthDayYear,
      );
      expect(forced.validRows.single.date, DateTime(2024, 3, 4));
    });

    test('month-name dates and ISO date-time cells', () {
      final r = parse(
        'Date,Category,Amount,Currency\n'
        '15 Jan 2024,Food,1,INR\n'
        '"Jan 16, 2024",Food,1,INR\n'
        '2024-01-17T09:05:00,Food,1,INR\n',
      );
      expect(r.errors, isEmpty);
      expect(r.validRows[0].date, DateTime(2024, 1, 15));
      expect(r.validRows[1].date, DateTime(2024, 1, 16));
      expect(r.validRows[2].date, DateTime(2024, 1, 17));
      expect(r.validRows[2].time, '09:05:00');
    });

    test('reports row-level errors with row numbers', () {
      final r = parse(
        'Date,Time,Category,Amount,Currency,Description\n'
        '2023-02-30,10:00,Food,10,INR,bad date\n'
        '2023-02-01,25:00,Food,10,INR,bad time\n'
        '2023-02-01,10:00,,10,INR,no category\n'
        '2023-02-01,10:00,Food,-5,INR,negative\n'
        '2023-02-01,10:00,Food,abc,INR,text amount\n'
        '2023-02-01,10:00,Food,0,INR,zero\n'
        '01/02/23,10:00,Food,10,INR,two digit year\n'
        '2023-02-01,10:00,Food,10,INR,ok\n',
      );
      expect(r.validRows.map((e) => e.rowNumber), [9]);
      expect(r.errors.map((e) => e.rowNumber), [2, 3, 4, 5, 6, 7, 8]);
      expect(r.errors[0].message, contains('Invalid date'));
      expect(r.errors[1].message, contains('Invalid time'));
      expect(r.errors[2].message, contains('Category is missing'));
      expect(r.errors[3].message, contains('greater than zero'));
      expect(r.errors[6].message, contains('4-digit year'));
      expect(r.hasCurrencyMismatch, isFalse);
    });

    test('currency mismatch is flagged and blocks import', () {
      final r = parse(
        'Date,Category,Amount,Currency\n2024-01-01,Food,10,USD\n2024-01-02,Food,10,INR\n',
      );
      expect(r.hasCurrencyMismatch, isTrue);
      expect(r.currencyMismatchRows, [2]);
      expect(r.errors.single.message, contains('does not match'));
    });

    test('missing columns, empty file, header only, unclosed quote', () {
      expect(
        () => parse('Date,Category,Amount\n2024-01-01,Food,1\n'),
        throwsA(
          isA<ExpenseCsvFormatException>().having(
            (e) => e.message,
            'message',
            contains('Currency'),
          ),
        ),
      );
      expect(() => parse('   '), throwsA(isA<ExpenseCsvFormatException>()));
      expect(
        () => parse('Date,Category,Amount,Currency\n\n'),
        throwsA(isA<ExpenseCsvFormatException>()),
      );
      expect(
        () => parse('Date,Category,Amount,Currency\n2024-01-01,"Food,1,INR\n'),
        throwsA(isA<ExpenseCsvFormatException>()),
      );
    });

    test('flags identical rows within the file', () {
      final r = parse(
        'Date,Category,Amount,Currency,Description\n'
        '2024-01-01,Food,10.00,INR,Tea\n'
        '2024-01-01,food,10,INR,Tea\n'
        '2024-01-01,Food,11,INR,Tea\n',
      );
      expect(r.identicalRowGroups, [
        [2, 3],
      ]);
    });

    test('normalises category whitespace', () {
      expect(ExpenseCsvParser.normalizeCategory('  Home   Expenses '), 'Home Expenses');
    });
  });
}
