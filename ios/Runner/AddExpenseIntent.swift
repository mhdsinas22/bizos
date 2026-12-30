import AppIntents
import Foundation

// MARK: - Dynamic Fetched Category Entity for AddExpenseIntent

@available(iOS 16.0, *)
struct VoiceExpenseCategoryEntity: AppEntity, Identifiable, Hashable {
  static var typeDisplayRepresentation: TypeDisplayRepresentation {
    TypeDisplayRepresentation(name: "Expense Category")
  }

  static var defaultQuery = VoiceExpenseCategoryQuery()

  var id: String
  var name: String

  var displayRepresentation: DisplayRepresentation {
    DisplayRepresentation(title: "\(name)")
  }

  init(id: String, name: String) {
    self.id = id
    self.name = name
  }

  init(from item: VoiceExpenseCategoryItem) {
    self.id = item.id
    self.name = item.name
  }
}

@available(iOS 16.0, *)
struct VoiceExpenseCategoryQuery: EntityQuery, EnumerableEntityQuery, EntityStringQuery {
  func entities(for identifiers: [VoiceExpenseCategoryEntity.ID]) async throws
    -> [VoiceExpenseCategoryEntity]
  {
    let fetched = try await VoiceExpenseBridge.shared.fetchCategories()
    let all = fetched.map(VoiceExpenseCategoryEntity.init(from:))
    return identifiers.compactMap { id in
      all.first {
        $0.id == id || $0.name.caseInsensitiveCompare(id) == .orderedSame
      }
    }
  }

  func suggestedEntities() async throws -> [VoiceExpenseCategoryEntity] {
    try await allEntities()
  }

  func allEntities() async throws -> [VoiceExpenseCategoryEntity] {
    let fetched = try await VoiceExpenseBridge.shared.fetchCategories()
    return fetched.map(VoiceExpenseCategoryEntity.init(from:))
  }

  func entities(matching string: String) async throws -> [VoiceExpenseCategoryEntity] {
    let all = try await allEntities()
    let query = string.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !query.isEmpty else { return all }
    return all.filter { $0.name.localizedCaseInsensitiveContains(query) }
  }
}

// MARK: - Payment Method Enum (Matches DB Check Constraint)

@available(iOS 16.0, *)
enum VoicePaymentMethodEnum: String, AppEnum {
  case cash = "Cash"
  case upi = "UPI"
  case bankTransfer = "Bank Transfer"
  case creditCard = "Credit Card"
  case debitCard = "Debit Card"
  case cheque = "Cheque"
  case wallet = "Wallet"
  case other = "Other"

  static var typeDisplayRepresentation: TypeDisplayRepresentation = "Payment Method"

  static var caseDisplayRepresentations: [Self: DisplayRepresentation] = [
    .cash: "Cash",
    .upi: "UPI",
    .bankTransfer: "Bank Transfer",
    .creditCard: "Credit Card",
    .debitCard: "Debit Card",
    .cheque: "Cheque",
    .wallet: "Wallet",
    .other: "Other",
  ]
}

// MARK: - Siri Voice Expense Intent (Works Hands-Free on iPhone & CarPlay Siri)

@available(iOS 16.0, *)
struct AddExpenseIntent: AppIntent {
  static var title: LocalizedStringResource = "Add Voice Expense"

  static var description = IntentDescription(
    "Speak naturally to log an expense into Haptic One, e.g. 250 rupees petrol expense."
  )

  /// Runs completely in the background via Siri voice dialogs so it remains
  /// compatible with hands-free CarPlay Siri without requiring a CarPlay entitlement.
  static var openAppWhenRun: Bool = false

  @Parameter(
    title: "Expense Details",
    description: "Natural voice sentence like 250 rupees petrol expense paid by UPI",
    requestValueDialog: IntentDialog(
      "Tell me what you spent, for example 250 rupees petrol expense."
    )
  )
  var utterance: String?

  @Parameter(
    title: "Amount",
    description: "Expense amount in INR",
    requestValueDialog: IntentDialog("How much did you spend?")
  )
  var amount: Double?

  @Parameter(
    title: "Category",
    description: "Expense category from your Haptic One account",
    requestValueDialog: IntentDialog("Which category?")
  )
  var category: VoiceExpenseCategoryEntity?

  @Parameter(
    title: "Payment Method",
    description: "How you paid for this expense"
  )
  var paymentMethod: VoicePaymentMethodEnum?

  @Parameter(
    title: "Description",
    description: "Optional description for the expense"
  )
  var expenseDescription: String?

  @Parameter(
    title: "Expense Date",
    description: "Date of the expense"
  )
  var expenseDate: Date?

  static var parameterSummary: some ParameterSummary {
    Summary("Add voice expense \(\.$utterance)") {
      \.$amount
      \.$category
      \.$paymentMethod
      \.$expenseDescription
      \.$expenseDate
    }
  }

  func perform() async throws -> some IntentResult & ProvidesDialog {
    // 1. If neither an utterance nor structured fields were supplied, ask the user.
    let trimmedUtterance = utterance?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if trimmedUtterance.isEmpty && amount == nil && category == nil {
      throw $utterance.needsValueError(
        IntentDialog("What did you spend, and how much?")
      )
    }

    // 2. Parse utterance & resolve categories through the shared Flutter/Dart domain layer.
    let draft: VoiceExpenseDraftPayload?
    if !trimmedUtterance.isEmpty {
      do {
        draft = try await VoiceExpenseBridge.shared.parseUtterance(trimmedUtterance)
      } catch let err as VoiceBridgeError {
        throw mapBridgeError(err)
      }
    } else {
      draft = nil
    }

    // 3. Validate / resolve amount (prompting if missing or <= 0).
    if let paramAmount = amount {
      guard paramAmount > 0, paramAmount.isFinite else {
        throw $amount.needsValueError(
          IntentDialog("Amount must be greater than zero. How much did you spend?")
        )
      }
    } else if let d = draft, d.hasInvalidAmount {
      throw $amount.needsValueError(
        IntentDialog("Amount must be greater than zero. How much did you spend?")
      )
    }

    guard let resolvedAmount = amount ?? draft?.amount,
      resolvedAmount > 0,
      resolvedAmount.isFinite
    else {
      throw $amount.needsValueError(IntentDialog("How much did you spend?"))
    }

    // 4. Resolve category strictly against the owner's fetched categories.
    let resolvedCategory: String
    if let explicitCategory = category {
      resolvedCategory = explicitCategory.name
    } else if let matched = draft?.matchedCategory, !matched.isEmpty {
      resolvedCategory = matched
    } else if let d = draft,
      d.categoryMatchStatus == "ambiguous",
      !d.ambiguousCategories.isEmpty
    {
      let candidates = d.ambiguousCategories.map(VoiceExpenseCategoryEntity.init(from:))
      throw $category.needsDisambiguationError(
        among: candidates,
        dialog: IntentDialog("Which category did you mean?")
      )
    } else {
      let available: [VoiceExpenseCategoryEntity]
      if let d = draft, !d.availableCategories.isEmpty {
        available = d.availableCategories.map(VoiceExpenseCategoryEntity.init(from:))
      } else {
        do {
          available = try await VoiceExpenseBridge.shared.fetchCategories().map(
            VoiceExpenseCategoryEntity.init(from:)
          )
        } catch let err as VoiceBridgeError {
          throw mapBridgeError(err)
        }
      }
      guard !available.isEmpty else {
        throw AddExpenseIntentError.noCategories
      }
      throw $category.needsDisambiguationError(
        among: available,
        dialog: IntentDialog("Which category?")
      )
    }

    // 5. Resolve payment method, date, time, and description.
    let resolvedPayment = paymentMethod?.rawValue ?? draft?.paymentMethod ?? "Cash"
    let resolvedDateString =
      expenseDate.map(Self.formatIsoDate)
      ?? draft?.expenseDate
      ?? Self.formatIsoDate(Date())
    let resolvedTime = draft?.expenseTime
    let resolvedDescription: String = {
      let explicit = expenseDescription?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      if !explicit.isEmpty { return explicit }
      let parsed = draft?.description.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      if !parsed.isEmpty { return parsed }
      return resolvedCategory
    }()

    let stableIdempotencyKey =
      draft?.idempotencyKey
      ?? "voice:ios:\(resolvedDateString):\(resolvedAmount):\(resolvedCategory.lowercased()):\(UUID().uuidString)"

    // 6. Explicitly confirm before saving.
    let formattedAmount = Self.formatAmount(resolvedAmount)
    let displayDate = Self.humanDateLabel(isoDate: resolvedDateString)
    let summary = """
      I found the following expense:

      Amount: ₹\(formattedAmount)
      Category: \(resolvedCategory)
      Payment: \(resolvedPayment)
      Date: \(displayDate)

      Should I save this expense?
      """

    try await requestConfirmation(
      result: .result(dialog: IntentDialog(stringLiteral: summary)),
      confirmationActionName: .add,
      showPrompt: true
    )

    // 7. Save via Flutter's SaveVoiceExpenseUseCase -> PersonalExpenseRepository.addExpense.
    let savePayload = VoiceExpenseSavePayload(
      idempotencyKey: stableIdempotencyKey,
      rawUtterance: trimmedUtterance.isEmpty ? resolvedDescription : trimmedUtterance,
      amount: resolvedAmount,
      category: resolvedCategory,
      paymentMethod: resolvedPayment,
      description: resolvedDescription,
      expenseDate: resolvedDateString,
      expenseTime: resolvedTime,
      confirmed: true
    )

    do {
      let saved = try await VoiceExpenseBridge.shared.saveExpense(savePayload)
      return .result(
        dialog: IntentDialog(
          "Saved ₹\(Self.formatAmount(saved.amount)) for \(saved.category) via \(saved.paymentMethod)."
        )
      )
    } catch let err as VoiceBridgeError {
      throw mapBridgeError(err)
    }
  }

  private func mapBridgeError(_ err: VoiceBridgeError) -> AddExpenseIntentError {
    switch err {
    case .authenticationRequired(let msg):
      return .authenticationRequired(msg)
    case .forbidden(let msg):
      return .forbidden(msg)
    case .bridgeUnavailable(let msg),
      .invalidResponse(let msg),
      .remoteError(let msg):
      return .operationFailed(msg)
    }
  }

  private static func formatIsoDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter.string(from: date)
  }

  private static func humanDateLabel(isoDate: String) -> String {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "yyyy-MM-dd"
    guard let parsed = formatter.date(from: isoDate) else { return isoDate }
    let cal = Calendar.current
    if cal.isDateInToday(parsed) { return "Today" }
    if cal.isDateInYesterday(parsed) { return "Yesterday" }
    let display = DateFormatter()
    display.dateFormat = "dd MMM yyyy"
    return display.string(from: parsed)
  }

  private static func formatAmount(_ value: Double) -> String {
    if value.rounded() == value {
      return String(Int(value))
    }
    return String(format: "%.2f", value)
  }
}

@available(iOS 16.0, *)
private enum AddExpenseIntentError: LocalizedError, CustomLocalizedStringResourceConvertible {
  case authenticationRequired(String)
  case forbidden(String)
  case noCategories
  case operationFailed(String)

  var errorDescription: String? {
    switch self {
    case .authenticationRequired(let msg),
      .forbidden(let msg),
      .operationFailed(let msg):
      return msg
    case .noCategories:
      return "No expense categories found in your Haptic One account."
    }
  }

  var localizedStringResource: LocalizedStringResource {
    LocalizedStringResource(stringLiteral: errorDescription ?? "Unable to add expense.")
  }
}
