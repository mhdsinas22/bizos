import 'dart:convert';
import 'package:bizos/core/utils/currency_registry.dart';
import 'package:intl/intl.dart';
import 'package:sealed_countries/sealed_countries.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bizos/features/currency/domain/entities/currency_entity.dart';

class CurrencyFormatter {
  static const String _prefKey = 'user_preferred_currency_code';

  static String _currentCurrencyCode = 'INR';
  static CurrencyEntity? _currentCurrency;

  /// Returns the currently active currency code (default 'INR').
  static String get currentCurrencyCode => _currentCurrencyCode;

  /// Returns the currently active CurrencyEntity.
  static CurrencyEntity? get currentCurrency => _currentCurrency;

  /// Returns the active currency symbol (e.g. '₹', '$', '€', 'د.إ').
  static String get currencySymbol {
    if (_currentCurrency != null) {
      return _currentCurrency!.symbol;
    }
    return CurrencyRegistry.getSymbol(_currentCurrencyCode, fallback: '₹');
  }

  /// Returns the active currency flag emoji (e.g. '🇮🇳', '🇺🇸', '🇪🇺').
  static String get currencyFlag {
    if (_currentCurrency != null && _currentCurrency!.primaryFlag.isNotEmpty) {
      return _currentCurrency!.primaryFlag;
    }
    return CurrencyRegistry.getFlag(_currentCurrencyCode);
  }

  /// Returns the official flag emoji for any given currency code.
  static String getCurrencyFlag(String code) {
    return CurrencyRegistry.getFlag(code);
  }

  /// Returns the authentic symbol for any given currency code.
  static String getCurrencySymbol(String code) {
    return CurrencyRegistry.getSymbol(code);
  }

  /// Initializes the currency formatter from SharedPreferences / cached user.
  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? code = prefs.getString(_prefKey);

      if (code == null || code.trim().isEmpty) {
        final userJson = prefs.getString('logged_in_user');
        if (userJson != null) {
          final map = jsonDecode(userJson) as Map<String, dynamic>;
          final userCurrency = map['currency_code'] ?? map['currencyCode'];
          if (userCurrency != null &&
              userCurrency.toString().trim().isNotEmpty) {
            code = userCurrency.toString().trim().toUpperCase();
          }
        }
      }

      setCurrencyCode(code ?? 'INR');
    } catch (_) {
      setCurrencyCode('INR');
    }
  }

  /// Sets the active currency from an entity.
  static void setCurrencyEntity(CurrencyEntity entity) {
    _currentCurrency = entity;
    _currentCurrencyCode = entity.code.toUpperCase();
  }

  /// Sets the active currency from a 3-letter ISO 4217 code.
  static void setCurrencyCode(String code) {
    final clean = code.trim().toUpperCase();
    _currentCurrencyCode = clean.isNotEmpty ? clean : 'INR';

    final flagEmoji = CurrencyRegistry.getFlag(_currentCurrencyCode);
    final fiat = FiatCurrency.maybeFromCode(_currentCurrencyCode);

    final rawSymbol = fiat?.symbol?.trim();
    final defaultSymbol = (rawSymbol != null && rawSymbol.isNotEmpty)
        ? rawSymbol
        : (fiat?.alternateSymbols != null &&
                  fiat!.alternateSymbols!.isNotEmpty
              ? fiat.alternateSymbols!.first
              : _currentCurrencyCode);
    final symbol = CurrencyRegistry.getSymbol(
      _currentCurrencyCode,
      fallback: defaultSymbol,
    );

    int decimalDigits = 2;
    if (fiat != null) {
      if (fiat.subunitToUnit <= 1) {
        decimalDigits = 0;
      } else if (fiat.subunitToUnit == 1000) {
        decimalDigits = 3;
      } else if (fiat.subunitToUnit == 10) {
        decimalDigits = 1;
      }
    }

    _currentCurrency = CurrencyEntity(
      code: _currentCurrencyCode,
      name: fiat?.name ?? _currentCurrencyCode,
      symbol: symbol,
      disambiguatedSymbol: symbol == '\$' && _currentCurrencyCode != 'USD'
          ? '${_currentCurrencyCode.substring(0, _currentCurrencyCode.length - 1)}\$'
          : (symbol == '\$' && _currentCurrencyCode == 'USD' ? 'US\$' : symbol),
      decimalDigits: decimalDigits,
      flagEmoji: flagEmoji,
      decimalMark: fiat?.decimalMark ?? '.',
      thousandsSeparator: fiat?.thousandsSeparator ?? ',',
      subunit: fiat?.subunit ?? '',
      countryFlags: [flagEmoji],
    );
  }

  /// Backwards-compatible alias for setCurrencyCode
  static void setCurrency(String code) => setCurrencyCode(code);

  /// Formats the given [amount] with currency symbol, grouping, and decimal precision.
  ///
  /// - [amount]: The numerical value to format.
  /// - [currencyCode]: Optional ISO 4217 code override. Defaults to active user currency.
  /// - [decimalDigits]: Optional explicit decimal precision override. Defaults to currency standard.
  /// - [showCode]: If true, appends or prepends ISO code (e.g. '$100.00 USD').
  static String format(
    num amount, {
    String? currencyCode,
    int? decimalDigits,
    bool showCode = false,
  }) {
    final code = (currencyCode != null && currencyCode.trim().isNotEmpty)
        ? currencyCode.trim().toUpperCase()
        : _currentCurrencyCode;

    CurrencyEntity? entity = (code == _currentCurrencyCode)
        ? _currentCurrency
        : null;

    if (entity == null) {
      final flagEmoji = CurrencyRegistry.getFlag(code);
      final fiat = FiatCurrency.maybeFromCode(code);
      final rawSymbol = fiat?.symbol?.trim();
      final defaultSymbol = (rawSymbol != null && rawSymbol.isNotEmpty)
          ? rawSymbol
          : (fiat?.alternateSymbols != null &&
                    fiat!.alternateSymbols!.isNotEmpty
                ? fiat.alternateSymbols!.first
                : code);
      final symbol = CurrencyRegistry.getSymbol(code, fallback: defaultSymbol);
      final digits = fiat != null
          ? (fiat.subunitToUnit <= 1 ? 0 : (fiat.subunitToUnit == 1000 ? 3 : 2))
          : 2;

      entity = CurrencyEntity(
        code: code,
        name: fiat?.name ?? code,
        symbol: symbol,
        disambiguatedSymbol: symbol,
        decimalDigits: digits,
        flagEmoji: flagEmoji,
        countryFlags: [flagEmoji],
      );
    }

    final String symbol = entity.symbol;
    final int digits = decimalDigits ?? entity.decimalDigits;

    try {
      final formatter = NumberFormat.currency(
        name: code,
        symbol: symbol,
        decimalDigits: digits,
      );
      final formatted = formatter.format(amount);
      if (showCode && !formatted.contains(code)) {
        return '$formatted $code';
      }
      return formatted;
    } catch (_) {
      final formattedNumber = amount.toStringAsFixed(digits);
      final spacing = symbol.length > 1 && !symbol.endsWith('\$') ? ' ' : '';
      return '$symbol$spacing$formattedNumber';
    }
  }

  /// Formats amount and prepends the official country flag (e.g., '🇺🇸 $1,250.00' or '🇮🇳 ₹1,250.00').
  static String formatWithFlag(
    num amount, {
    String? currencyCode,
    int? decimalDigits,
  }) {
    final code = (currencyCode != null && currencyCode.trim().isNotEmpty)
        ? currencyCode.trim().toUpperCase()
        : _currentCurrencyCode;
    final flag = getCurrencyFlag(code);
    return '$flag ${format(amount, currencyCode: code, decimalDigits: decimalDigits)}';
  }
}
