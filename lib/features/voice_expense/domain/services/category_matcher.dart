import 'package:bizos/features/personal_expense/domain/entities/personal_expense_category_entity.dart';
import 'package:bizos/features/voice_expense/domain/entities/voice_expense_draft.dart';

class CategoryMatcher {
  /// Maps common spoken terms to canonical category names, applied ONLY when
  /// the target category actually exists in the user's fetched categories.
  static const Map<String, String> _aliasToCanonical = {
    // Fuel
    'petrol': 'fuel',
    'diesel': 'fuel',
    'gas': 'fuel',
    'gasoline': 'fuel',
    'cng': 'fuel',
    'refuel': 'fuel',
    'fueling': 'fuel',
    'petrol pump': 'fuel',
    'ev charging': 'fuel',
    // Food
    'restaurant': 'food',
    'restaurants': 'food',
    'lunch': 'food',
    'dinner': 'food',
    'breakfast': 'food',
    'brunch': 'food',
    'snack': 'food',
    'snacks': 'food',
    'meal': 'food',
    'meals': 'food',
    'coffee': 'food',
    'tea': 'food',
    'cafe': 'food',
    'dining': 'food',
    'groceries': 'food',
    'grocery': 'food',
    'swiggy': 'food',
    'zomato': 'food',
    'tiffin': 'food',
    'biryani': 'food',
    'pizza': 'food',
    // Travel
    'travelling': 'travel',
    'traveling': 'travel',
    'travels': 'travel',
    'taxi': 'travel',
    'cab': 'travel',
    'uber': 'travel',
    'ola': 'travel',
    'rapido': 'travel',
    'auto': 'travel',
    'rickshaw': 'travel',
    'bus': 'travel',
    'train': 'travel',
    'metro': 'travel',
    'flight': 'travel',
    'airline': 'travel',
    'ticket': 'travel',
    'tickets': 'travel',
    'commute': 'travel',
    'trip': 'travel',
    'toll': 'travel',
    'parking': 'travel',
    // Shopping
    'shop': 'shopping',
    'mall': 'shopping',
    'clothes': 'shopping',
    'clothing': 'shopping',
    'amazon': 'shopping',
    'flipkart': 'shopping',
    'myntra': 'shopping',
    'purchase': 'shopping',
    'electronics': 'shopping',
    'shoes': 'shopping',
    // Medical
    'medicine': 'medical',
    'medicines': 'medical',
    'doctor': 'medical',
    'hospital': 'medical',
    'pharmacy': 'medical',
    'chemist': 'medical',
    'clinic': 'medical',
    'health': 'medical',
    'healthcare': 'medical',
    'checkup': 'medical',
    'tablets': 'medical',
    // Bills
    'bill': 'bills',
    'electricity': 'bills',
    'power': 'bills',
    'water': 'bills',
    'internet': 'bills',
    'wifi': 'bills',
    'broadband': 'bills',
    'recharge': 'bills',
    'mobile': 'bills',
    'phone': 'bills',
    'rent': 'bills',
    'utility': 'bills',
    'utilities': 'bills',
    'dth': 'bills',
    'gas bill': 'bills',
    // Entertainment
    'movie': 'entertainment',
    'movies': 'entertainment',
    'cinema': 'entertainment',
    'netflix': 'entertainment',
    'spotify': 'entertainment',
    'concert': 'entertainment',
    'game': 'entertainment',
    'games': 'entertainment',
    'outing': 'entertainment',
    'theatre': 'entertainment',
    // Education
    'book': 'education',
    'books': 'education',
    'course': 'education',
    'courses': 'education',
    'tuition': 'education',
    'school': 'education',
    'college': 'education',
    'fees': 'education',
    'stationery': 'education',
    // Family
    'kids': 'family',
    'parents': 'family',
    'home': 'family',
    'household': 'family',
    'gift': 'family',
    'gifts': 'family',
    // Investment
    'sip': 'investment',
    'mutual fund': 'investment',
    'stocks': 'investment',
    'shares': 'investment',
    'gold': 'investment',
    'fd': 'investment',
    'deposit': 'investment',
  };

  CategoryMatchResult match({
    required String? spokenText,
    required List<PersonalExpenseCategoryEntity> categories,
  }) {
    final uniqueCategories = _deduplicate(categories);
    if (uniqueCategories.isEmpty ||
        spokenText == null ||
        spokenText.trim().isEmpty) {
      return CategoryMatchResult(
        status: CategoryMatchStatus.unmatched,
        candidates: uniqueCategories,
      );
    }

    final normalizedHint = _normalize(spokenText);
    if (normalizedHint.isEmpty) {
      return CategoryMatchResult(
        status: CategoryMatchStatus.unmatched,
        candidates: uniqueCategories,
      );
    }

    // 1. Exact case-insensitive match against fetched category names.
    final exactMatches = uniqueCategories
        .where((c) => _normalize(c.name) == normalizedHint)
        .toList();
    if (exactMatches.length == 1) {
      return CategoryMatchResult(
        status: CategoryMatchStatus.matched,
        matchedCategory: exactMatches.first,
        candidates: exactMatches,
      );
    }
    if (exactMatches.length > 1) {
      return CategoryMatchResult(
        status: CategoryMatchStatus.ambiguous,
        candidates: exactMatches,
      );
    }

    // 2. Stem / plural-insensitive match against fetched category names.
    final hintStem = _stem(normalizedHint);
    final stemMatches = uniqueCategories
        .where((c) => _stem(_normalize(c.name)) == hintStem)
        .toList();
    if (stemMatches.length == 1) {
      return CategoryMatchResult(
        status: CategoryMatchStatus.matched,
        matchedCategory: stemMatches.first,
        candidates: stemMatches,
      );
    }
    if (stemMatches.length > 1) {
      return CategoryMatchResult(
        status: CategoryMatchStatus.ambiguous,
        candidates: stemMatches,
      );
    }

    // 3. Direct token containment in fetched categories (check custom & system categories
    //    before alias fallback so e.g. "Car Petrol" / "Bike Petrol" surfaces ambiguity).
    final hintTokens = _tokenize(normalizedHint);
    final tokenMatches = _findTokenMatches(
      hintTokens: hintTokens,
      normalizedHint: normalizedHint,
      categories: uniqueCategories,
    );
    if (tokenMatches.length > 1) {
      return CategoryMatchResult(
        status: CategoryMatchStatus.ambiguous,
        candidates: tokenMatches,
      );
    }
    if (tokenMatches.length == 1) {
      return CategoryMatchResult(
        status: CategoryMatchStatus.matched,
        matchedCategory: tokenMatches.first,
        candidates: tokenMatches,
      );
    }

    // 4. Alias resolution against actually fetched categories.
    final aliasMatches = _matchByAliases(
      normalizedHint: normalizedHint,
      hintTokens: hintTokens,
      categories: uniqueCategories,
    );
    if (aliasMatches.length == 1) {
      return CategoryMatchResult(
        status: CategoryMatchStatus.matched,
        matchedCategory: aliasMatches.first,
        candidates: aliasMatches,
      );
    }
    if (aliasMatches.length > 1) {
      return CategoryMatchResult(
        status: CategoryMatchStatus.ambiguous,
        candidates: aliasMatches,
      );
    }

    return CategoryMatchResult(
      status: CategoryMatchStatus.unmatched,
      candidates: uniqueCategories,
    );
  }

  List<PersonalExpenseCategoryEntity> _findTokenMatches({
    required List<String> hintTokens,
    required String normalizedHint,
    required List<PersonalExpenseCategoryEntity> categories,
  }) {
    final matches = <PersonalExpenseCategoryEntity>[];

    for (final category in categories) {
      final catNorm = _normalize(category.name);
      final catTokens = _tokenize(catNorm);

      var matched = false;
      for (final hToken in hintTokens) {
        if (hToken.length < 3) continue;
        final hStem = _stem(hToken);
        for (final cToken in catTokens) {
          if (cToken.length < 3) continue;
          final cStem = _stem(cToken);
          if (hToken == cToken || hStem == cStem) {
            matched = true;
            break;
          }
        }
        if (matched) break;
      }

      if (!matched && normalizedHint.length >= 3) {
        if (catTokens.any((c) => c == normalizedHint) ||
            hintTokens.any((h) => h == catNorm)) {
          matched = true;
        }
      }

      if (matched) {
        matches.add(category);
      }
    }

    return matches;
  }

  List<PersonalExpenseCategoryEntity> _matchByAliases({
    required String normalizedHint,
    required List<String> hintTokens,
    required List<PersonalExpenseCategoryEntity> categories,
  }) {
    final canonicalTargets = <String>{};

    final fullAlias = _aliasToCanonical[normalizedHint];
    if (fullAlias != null) {
      canonicalTargets.add(fullAlias);
    }

    // Check 2-word phrases in hint
    for (var i = 0; i < hintTokens.length - 1; i++) {
      final bigram = '${hintTokens[i]} ${hintTokens[i + 1]}';
      final bigramAlias = _aliasToCanonical[bigram];
      if (bigramAlias != null) {
        canonicalTargets.add(bigramAlias);
      }
    }

    // Check individual tokens
    for (final token in hintTokens) {
      final tokenAlias = _aliasToCanonical[token];
      if (tokenAlias != null) {
        canonicalTargets.add(tokenAlias);
      }
    }

    if (canonicalTargets.isEmpty) return const [];

    final matchedCategories = <PersonalExpenseCategoryEntity>[];
    for (final target in canonicalTargets) {
      // Prefer exact category with canonical name (e.g., "Fuel")
      final exact = categories
          .where((c) => _normalize(c.name) == target)
          .toList();
      if (exact.isNotEmpty) {
        matchedCategories.addAll(exact);
        continue;
      }

      // Otherwise check if any user category contains that canonical target word
      // (e.g. "Car Fuel" and "Bike Fuel" when "Fuel" isn't present -> ambiguous).
      final partial = categories
          .where((c) => _tokenize(_normalize(c.name)).contains(target))
          .toList();
      matchedCategories.addAll(partial);
    }

    return _deduplicate(matchedCategories);
  }

  List<PersonalExpenseCategoryEntity> _deduplicate(
    List<PersonalExpenseCategoryEntity> categories,
  ) {
    final seen = <String>{};
    final result = <PersonalExpenseCategoryEntity>[];
    for (final category in categories) {
      final key = _normalize(category.name);
      if (key.isEmpty || !seen.add(key)) continue;
      result.add(category);
    }
    return result;
  }

  String _normalize(String text) {
    return text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  List<String> _tokenize(String normalized) {
    return normalized
        .split(RegExp(r'[^a-z0-9]+'))
        .where((t) => t.isNotEmpty)
        .toList();
  }

  String _stem(String token) {
    var s = token;
    if (s.endsWith('lling') && s.length > 6) {
      s = s.substring(0, s.length - 4);
    } else if (s.endsWith('ing') && s.length > 5) {
      s = s.substring(0, s.length - 3);
    } else if (s.endsWith('ies') && s.length > 4) {
      s = '${s.substring(0, s.length - 3)}y';
    } else if (s.endsWith('es') && s.length > 4) {
      s = s.substring(0, s.length - 2);
    } else if (s.endsWith('s') && s.length > 3) {
      s = s.substring(0, s.length - 1);
    }
    return s;
  }
}
