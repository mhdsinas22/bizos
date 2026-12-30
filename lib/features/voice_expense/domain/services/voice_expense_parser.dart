import 'package:equatable/equatable.dart';

class ParsedVoiceExpense extends Equatable {
  final String rawUtterance;
  final double? amount;
  final bool hasInvalidAmount;
  final String? invalidAmountReason;
  final String? categoryHint;
  final String paymentMethod;
  final bool isPaymentMethodExplicit;
  final String description;
  final DateTime expenseDate;
  final bool isDateExplicit;
  final String? expenseTime;
  final String currencyCode;

  const ParsedVoiceExpense({
    required this.rawUtterance,
    this.amount,
    this.hasInvalidAmount = false,
    this.invalidAmountReason,
    this.categoryHint,
    this.paymentMethod = 'Cash',
    this.isPaymentMethodExplicit = false,
    this.description = '',
    required this.expenseDate,
    this.isDateExplicit = false,
    this.expenseTime,
    this.currencyCode = 'INR',
  });

  @override
  List<Object?> get props => [
    rawUtterance,
    amount,
    hasInvalidAmount,
    invalidAmountReason,
    categoryHint,
    paymentMethod,
    isPaymentMethodExplicit,
    description,
    expenseDate,
    isDateExplicit,
    expenseTime,
    currencyCode,
  ];
}

class VoiceExpenseParser {
  static const double maxAllowedAmount = 1000000000;

  static const List<String> allowedPaymentMethods = [
    'Cash',
    'UPI',
    'Bank Transfer',
    'Credit Card',
    'Debit Card',
    'Cheque',
    'Wallet',
    'Other',
  ];

  final DateTime Function() _nowProvider;

  VoiceExpenseParser({DateTime Function()? nowProvider})
    : _nowProvider = nowProvider ?? DateTime.now;

  ParsedVoiceExpense parse(String utterance) {
    final trimmed = utterance.trim();
    final now = _nowProvider();
    final defaultDate = DateTime(now.year, now.month, now.day);

    if (trimmed.isEmpty) {
      return ParsedVoiceExpense(
        rawUtterance: trimmed,
        expenseDate: defaultDate,
      );
    }

    var working = trimmed;

    // 1. Extract time first so clock digits (e.g. "10:30 am", "9 pm") are not treated as amounts.
    final timeExtraction = _extractTime(working);
    working = timeExtraction.remaining;

    // 2. Extract date next so date numbers (e.g. "2026-12-04", "2 days ago") are not treated as amounts.
    final dateExtraction = _extractDate(working, now);
    working = dateExtraction.remaining;

    // 3. Extract payment method before cleaning description/category hint.
    final paymentExtraction = _extractPaymentMethod(working);
    working = paymentExtraction.remaining;

    // 4. Check for negative or zero amount before positive extraction.
    final invalidAmount = _detectInvalidAmount(working);
    if (invalidAmount != null) {
      final hint = _extractCategoryHint(working);
      return ParsedVoiceExpense(
        rawUtterance: trimmed,
        amount: null,
        hasInvalidAmount: true,
        invalidAmountReason: invalidAmount,
        categoryHint: hint,
        paymentMethod: paymentExtraction.paymentMethod,
        isPaymentMethodExplicit: paymentExtraction.isExplicit,
        description: _formatDescription(hint),
        expenseDate: dateExtraction.date,
        isDateExplicit: dateExtraction.isExplicit,
        expenseTime: timeExtraction.expenseTime,
        currencyCode: 'INR',
      );
    }

    // 5. Extract positive amount.
    final amountExtraction = _extractAmount(working);
    working = amountExtraction.remaining;

    // 6. Remaining meaningful text becomes categoryHint + description.
    final hint = _extractCategoryHint(working);
    final description = _formatDescription(hint);

    return ParsedVoiceExpense(
      rawUtterance: trimmed,
      amount: amountExtraction.amount,
      hasInvalidAmount: amountExtraction.isInvalid,
      invalidAmountReason: amountExtraction.invalidReason,
      categoryHint: hint,
      paymentMethod: paymentExtraction.paymentMethod,
      isPaymentMethodExplicit: paymentExtraction.isExplicit,
      description: description,
      expenseDate: dateExtraction.date,
      isDateExplicit: dateExtraction.isExplicit,
      expenseTime: timeExtraction.expenseTime,
      currencyCode: 'INR',
    );
  }

  static String sanitizePaymentMethod(String? method) {
    if (method == null || method.trim().isEmpty) return 'Cash';
    final clean = method.trim().toLowerCase();
    for (final allowed in allowedPaymentMethods) {
      if (allowed.toLowerCase() == clean) {
        return allowed;
      }
    }
    return 'Cash';
  }

  _TimeExtraction _extractTime(String input) {
    // Match "at 8:30 pm", "8:30pm", "at 9 pm", "at 14:20", "14:20:00"
    final amPmRegex = RegExp(
      r'\b(?:at\s+)?([1-9]|1[0-2])(?::([0-5]\d))?\s*(am|pm|a\.m\.|p\.m\.)\b',
      caseSensitive: false,
    );
    final amPmMatch = amPmRegex.firstMatch(input);
    if (amPmMatch != null) {
      var hour = int.parse(amPmMatch.group(1)!);
      final minute = int.tryParse(amPmMatch.group(2) ?? '0') ?? 0;
      final meridiem = amPmMatch.group(3)!.toLowerCase().replaceAll('.', '');
      if (meridiem == 'pm' && hour < 12) hour += 12;
      if (meridiem == 'am' && hour == 12) hour = 0;
      final formatted =
          '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}:00';
      return _TimeExtraction(
        expenseTime: formatted,
        remaining: _removeMatch(input, amPmMatch),
      );
    }

    final twentyFourRegex = RegExp(
      r'\b(?:at\s+)?([01]?\d|2[0-3]):([0-5]\d)(?::([0-5]\d))?\b',
      caseSensitive: false,
    );
    final twentyFourMatch = twentyFourRegex.firstMatch(input);
    if (twentyFourMatch != null) {
      final hour = int.parse(twentyFourMatch.group(1)!);
      final minute = int.parse(twentyFourMatch.group(2)!);
      final second = int.tryParse(twentyFourMatch.group(3) ?? '0') ?? 0;
      final formatted =
          '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}:${second.toString().padLeft(2, '0')}';
      return _TimeExtraction(
        expenseTime: formatted,
        remaining: _removeMatch(input, twentyFourMatch),
      );
    }

    return _TimeExtraction(expenseTime: null, remaining: input);
  }

  _DateExtraction _extractDate(String input, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);

    final dayBeforeRegex = RegExp(
      r'\bday\s+before\s+yesterday\b',
      caseSensitive: false,
    );
    final dayBeforeMatch = dayBeforeRegex.firstMatch(input);
    if (dayBeforeMatch != null) {
      return _DateExtraction(
        date: today.subtract(const Duration(days: 2)),
        isExplicit: true,
        remaining: _removeMatch(input, dayBeforeMatch),
      );
    }

    final yesterdayRegex = RegExp(r'\byesterday\b', caseSensitive: false);
    final yesterdayMatch = yesterdayRegex.firstMatch(input);
    if (yesterdayMatch != null) {
      return _DateExtraction(
        date: today.subtract(const Duration(days: 1)),
        isExplicit: true,
        remaining: _removeMatch(input, yesterdayMatch),
      );
    }

    final todayRegex = RegExp(r'\btoday\b', caseSensitive: false);
    final todayMatch = todayRegex.firstMatch(input);
    if (todayMatch != null) {
      return _DateExtraction(
        date: today,
        isExplicit: true,
        remaining: _removeMatch(input, todayMatch),
      );
    }

    final daysAgoRegex = RegExp(
      r'\b(\d+)\s+days?\s+ago\b',
      caseSensitive: false,
    );
    final daysAgoMatch = daysAgoRegex.firstMatch(input);
    if (daysAgoMatch != null) {
      final days = int.tryParse(daysAgoMatch.group(1)!) ?? 0;
      return _DateExtraction(
        date: today.subtract(Duration(days: days)),
        isExplicit: true,
        remaining: _removeMatch(input, daysAgoMatch),
      );
    }

    final isoRegex = RegExp(r'\b(20\d{2})-(\d{2})-(\d{2})\b');
    final isoMatch = isoRegex.firstMatch(input);
    if (isoMatch != null) {
      final year = int.parse(isoMatch.group(1)!);
      final month = int.parse(isoMatch.group(2)!);
      final day = int.parse(isoMatch.group(3)!);
      if (month >= 1 && month <= 12 && day >= 1 && day <= 31) {
        return _DateExtraction(
          date: DateTime(year, month, day),
          isExplicit: true,
          remaining: _removeMatch(input, isoMatch),
        );
      }
    }

    final slashRegex = RegExp(
      r'\b(?:on\s+)?(\d{1,2})[/-](\d{1,2})[/-](20\d{2})\b',
      caseSensitive: false,
    );
    final slashMatch = slashRegex.firstMatch(input);
    if (slashMatch != null) {
      final day = int.parse(slashMatch.group(1)!);
      final month = int.parse(slashMatch.group(2)!);
      final year = int.parse(slashMatch.group(3)!);
      if (month >= 1 && month <= 12 && day >= 1 && day <= 31) {
        return _DateExtraction(
          date: DateTime(year, month, day),
          isExplicit: true,
          remaining: _removeMatch(input, slashMatch),
        );
      }
    }

    const monthMap = {
      'jan': 1,
      'january': 1,
      'feb': 2,
      'february': 2,
      'mar': 3,
      'march': 3,
      'apr': 4,
      'april': 4,
      'may': 5,
      'jun': 6,
      'june': 6,
      'jul': 7,
      'july': 7,
      'aug': 8,
      'august': 8,
      'sep': 9,
      'sept': 9,
      'september': 9,
      'oct': 10,
      'october': 10,
      'nov': 11,
      'november': 11,
      'dec': 12,
      'december': 12,
    };

    final dmyMonthRegex = RegExp(
      r'\b(?:on\s+)?(\d{1,2})(?:st|nd|rd|th)?\s+(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|aug(?:ust)?|sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)(?:\s+(20\d{2}))?\b',
      caseSensitive: false,
    );
    final dmyMatch = dmyMonthRegex.firstMatch(input);
    if (dmyMatch != null) {
      final day = int.parse(dmyMatch.group(1)!);
      final monthKey = dmyMatch.group(2)!.toLowerCase();
      final month = monthMap[monthKey];
      final year = int.tryParse(dmyMatch.group(3) ?? '') ?? now.year;
      if (month != null && day >= 1 && day <= 31) {
        return _DateExtraction(
          date: DateTime(year, month, day),
          isExplicit: true,
          remaining: _removeMatch(input, dmyMatch),
        );
      }
    }

    return _DateExtraction(date: today, isExplicit: false, remaining: input);
  }

  _PaymentExtraction _extractPaymentMethod(String input) {
    final patterns = <({RegExp regex, String canonical})>[
      (
        regex: RegExp(
          r'\b(?:paid\s+)?(?:by|via|using|through|with|from)?\s*(?:upi|gpay|google\s*pay|phone\s*pe|phonepe|bhim|paytm\s*upi)\b',
          caseSensitive: false,
        ),
        canonical: 'UPI',
      ),
      (
        regex: RegExp(
          r'\b(?:paid\s+)?(?:by|via|using|through|with|from)?\s*(?:credit\s*card|visa\s*credit|mastercard\s*credit)\b',
          caseSensitive: false,
        ),
        canonical: 'Credit Card',
      ),
      (
        regex: RegExp(
          r'\b(?:paid\s+)?(?:by|via|using|through|with|from)?\s*(?:debit\s*card|atm\s*card)\b',
          caseSensitive: false,
        ),
        canonical: 'Debit Card',
      ),
      (
        regex: RegExp(
          r'\b(?:paid\s+)?(?:by|via|using|through|with|from)?\s*(?:bank\s*transfer|neft|imps|rtgs|net\s*banking|netbanking|wire\s*transfer)\b',
          caseSensitive: false,
        ),
        canonical: 'Bank Transfer',
      ),
      (
        regex: RegExp(
          r'\b(?:paid\s+)?(?:by|via|using|through|with|from)?\s*(?:cheque|check)\b',
          caseSensitive: false,
        ),
        canonical: 'Cheque',
      ),
      (
        regex: RegExp(
          r'\b(?:paid\s+)?(?:by|via|using|through|with|from)?\s*(?:digital\s*wallet|paytm\s*wallet|amazon\s*pay|mobikwik|wallet)\b',
          caseSensitive: false,
        ),
        canonical: 'Wallet',
      ),
      (
        regex: RegExp(
          r'\b(?:paid\s+)?(?:by|via|using|through|with|from|in)?\s*cash\b',
          caseSensitive: false,
        ),
        canonical: 'Cash',
      ),
    ];

    for (final entry in patterns) {
      final match = entry.regex.firstMatch(input);
      if (match != null) {
        return _PaymentExtraction(
          paymentMethod: entry.canonical,
          isExplicit: true,
          remaining: _removeMatch(input, match),
        );
      }
    }

    return _PaymentExtraction(
      paymentMethod: 'Cash',
      isExplicit: false,
      remaining: input,
    );
  }

  String? _detectInvalidAmount(String input) {
    final negativeCurrency = RegExp(
      r'(?:₹|rs\.?|inr)\s*-\s*[\d,]+(?:\.\d+)?',
      caseSensitive: false,
    );
    if (negativeCurrency.hasMatch(input)) {
      return 'Amount must be greater than zero.';
    }

    final negativeNumber = RegExp(
      r'(?:^|\s)-\s*[\d,]+(?:\.\d+)?\s*(?:rupees?|rs\.?|inr)?(?=\s|$|\b)',
      caseSensitive: false,
    );
    if (negativeNumber.hasMatch(input)) {
      return 'Amount must be greater than zero.';
    }

    final zeroWord = RegExp(
      r'\bzero\s*(?:rupees?|rs\.?|inr)\b|\b(?:add|spent|spend|paid)\s+zero\b|^zero$',
      caseSensitive: false,
    );
    if (zeroWord.hasMatch(input.trim())) {
      return 'Amount must be greater than zero.';
    }

    final zeroNum = RegExp(
      r'(?:(?:₹|rs\.?|inr)\s*0+(?:\.0+)?\b|\b0+(?:\.0+)?\s*(?:rupees?|rs\.?|inr)\b|^0+(?:\.0+)?$)',
      caseSensitive: false,
    );
    if (zeroNum.hasMatch(input.trim())) {
      return 'Amount must be greater than zero.';
    }

    return null;
  }

  _AmountExtraction _extractAmount(String input) {
    final patterns = <RegExp>[
      // ₹250, Rs. 250, INR 1,200.50
      RegExp(
        r'(?:₹|rs\.?|inr)\s*([\d,]+(?:\.\d{1,2})?)',
        caseSensitive: false,
      ),
      // 250 rupees, 1,200 rs, 500 inr
      RegExp(
        r'\b([\d,]+(?:\.\d{1,2})?)\s*(?:rupees?|rs\.?|inr|bucks?)\b',
        caseSensitive: false,
      ),
      // Contextual number: "spent 1200 on shopping", "add 250 petrol"
      RegExp(
        r'\b(?:add|log|record|enter|spent|spend|paid|pay|for|of)\s+([\d,]+(?:\.\d{1,2})?)\b',
        caseSensitive: false,
      ),
      // Standalone number (e.g. follow-up "250")
      RegExp(r'(?<!\d)([\d,]+(?:\.\d{1,2})?)(?!\d)'),
    ];

    for (final regex in patterns) {
      final match = regex.firstMatch(input);
      if (match != null) {
        final rawNum = match.group(1)!.replaceAll(',', '');
        final value = double.tryParse(rawNum);
        if (value == null || !value.isFinite || value <= 0) {
          return _AmountExtraction(
            amount: null,
            isInvalid: true,
            invalidReason: 'Amount must be greater than zero.',
            remaining: _removeMatch(input, match),
          );
        }
        if (value > maxAllowedAmount) {
          return _AmountExtraction(
            amount: null,
            isInvalid: true,
            invalidReason: 'Amount exceeds the maximum allowed limit.',
            remaining: _removeMatch(input, match),
          );
        }
        return _AmountExtraction(
          amount: value,
          isInvalid: false,
          remaining: _removeMatch(input, match),
        );
      }
    }

    return _AmountExtraction(amount: null, isInvalid: false, remaining: input);
  }

  String? _extractCategoryHint(String remaining) {
    var cleaned = remaining
        .replaceAll(
          RegExp(r'\b(?:in\s+)?haptic(?:\s+one)?\b', caseSensitive: false),
          ' ',
        )
        .replaceAll(
          RegExp(
            r'\b(?:please|add|log|record|enter|create|save|i|me|my|spent|spend|paid|pay|expenses?|rupees?|rs\.?|inr|bucks?|for|on|of|to|an?|the|with|by|via|using|was|is|at)\b',
            caseSensitive: false,
          ),
          ' ',
        )
        .replaceAll(RegExp(r'[₹.,!?;:]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (cleaned.isEmpty) return null;
    return cleaned;
  }

  String _formatDescription(String? hint) {
    if (hint == null || hint.trim().isEmpty) return '';
    final words = hint.trim().split(RegExp(r'\s+'));
    return words
        .map((w) {
          if (w.isEmpty) return '';
          return '${w[0].toUpperCase()}${w.substring(1)}';
        })
        .join(' ');
  }

  String _removeMatch(String source, RegExpMatch match) {
    final before = source.substring(0, match.start);
    final after = source.substring(match.end);
    return '$before $after'.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

class _TimeExtraction {
  final String? expenseTime;
  final String remaining;
  const _TimeExtraction({required this.expenseTime, required this.remaining});
}

class _DateExtraction {
  final DateTime date;
  final bool isExplicit;
  final String remaining;
  const _DateExtraction({
    required this.date,
    required this.isExplicit,
    required this.remaining,
  });
}

class _PaymentExtraction {
  final String paymentMethod;
  final bool isExplicit;
  final String remaining;
  const _PaymentExtraction({
    required this.paymentMethod,
    required this.isExplicit,
    required this.remaining,
  });
}

class _AmountExtraction {
  final double? amount;
  final bool isInvalid;
  final String? invalidReason;
  final String remaining;
  const _AmountExtraction({
    required this.amount,
    required this.isInvalid,
    this.invalidReason,
    required this.remaining,
  });
}
