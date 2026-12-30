import AVFoundation
import Flutter
import Foundation
import Speech

struct VoiceExpenseCategoryItem: Hashable {
  let id: String
  let name: String
  let isSystem: Bool
}

struct VoiceExpenseDraftPayload {
  let idempotencyKey: String
  let rawUtterance: String
  let amount: Double?
  let hasInvalidAmount: Bool
  let invalidAmountReason: String?
  let categoryHint: String?
  let matchedCategory: String?
  let categoryMatchStatus: String
  let ambiguousCategories: [VoiceExpenseCategoryItem]
  let availableCategories: [VoiceExpenseCategoryItem]
  let paymentMethod: String
  let isPaymentMethodExplicit: Bool
  let description: String
  let expenseDate: String
  let expenseTime: String?
  let currencyCode: String
  let nextFollowUp: String
  let prompt: String
  let confirmationSummary: String?
}

struct VoiceExpenseSavePayload {
  let idempotencyKey: String
  let rawUtterance: String
  let amount: Double
  let category: String
  let paymentMethod: String
  let description: String
  let expenseDate: String
  let expenseTime: String?
  let confirmed: Bool
}

struct VoiceExpenseSavedResult {
  let id: String
  let amount: Double
  let category: String
  let paymentMethod: String
  let expenseDate: String
}

enum VoiceBridgeError: LocalizedError {
  case authenticationRequired(String)
  case forbidden(String)
  case bridgeUnavailable(String)
  case invalidResponse(String)
  case remoteError(String)

  var errorDescription: String? {
    switch self {
    case .authenticationRequired(let msg),
         .forbidden(let msg),
         .bridgeUnavailable(let msg),
         .invalidResponse(let msg),
         .remoteError(let msg):
      return msg
    }
  }
}

final class VoiceExpenseBridge: NSObject {
  static let shared = VoiceExpenseBridge()
  static let channelName = "com.hapticone.app/voice_expense"

  private var foregroundChannel: FlutterMethodChannel?
  private var headlessEngine: FlutterEngine?
  private var headlessChannel: FlutterMethodChannel?
  private var isHeadlessReady = false
  private var readyContinuations: [CheckedContinuation<FlutterMethodChannel, Error>] = []

  private var pendingLaunchPayload: [String: Any]?

  // Speech recognition state for in-app mic button
  private var speechRecognizer: SFSpeechRecognizer?
  private var audioEngine: AVAudioEngine?
  private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
  private var recognitionTask: SFSpeechRecognitionTask?
  private var activeSpeechResult: FlutterResult?
  private var latestTranscript: String = ""
  private var speechTimeoutWorkItem: DispatchWorkItem?

  private override init() {
    super.init()
  }

  func setup(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: Self.channelName,
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handleMethodCall(call, result: result)
    }
    foregroundChannel = channel

    if let pending = pendingLaunchPayload {
      pendingLaunchPayload = nil
      channel.invokeMethod("onVoiceExpenseLaunched", arguments: pending)
    }
  }

  @discardableResult
  func handleOpenURL(_ url: URL) -> Bool {
    guard let scheme = url.scheme?.lowercased(),
          scheme == "voryn" || scheme == "haptic"
    else {
      return false
    }
    guard let host = url.host?.lowercased(),
          host == "voice-expense" || host == "voice_expense"
    else {
      return false
    }

    var payload: [String: Any] = ["autoListen": true]
    if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
       let items = components.queryItems {
      for item in items {
        if let value = item.value, !value.isEmpty {
          if item.name == "q" || item.name == "query" || item.name == "utterance" {
            payload["query"] = value
            payload["autoListen"] = false
          } else {
            payload[item.name] = value
          }
        }
      }
    }

    if let channel = foregroundChannel {
      channel.invokeMethod("onVoiceExpenseLaunched", arguments: payload)
    } else {
      pendingLaunchPayload = payload
    }
    return true
  }

  // MARK: - App Intents -> Flutter Channel (Foreground or Headless)

  func fetchCategories() async throws -> [VoiceExpenseCategoryItem] {
    let raw = try await invokeFlutter(method: "getCategories", arguments: nil)
    guard let array = raw as? [[String: Any]] else {
      throw VoiceBridgeError.invalidResponse("Unable to decode categories from Haptic One.")
    }
    return parseCategoryItems(array)
  }

  func parseUtterance(_ utterance: String) async throws -> VoiceExpenseDraftPayload {
    let raw = try await invokeFlutter(
      method: "parseUtterance",
      arguments: ["utterance": utterance]
    )
    guard let dict = raw as? [String: Any] else {
      throw VoiceBridgeError.invalidResponse("Unable to parse voice expense.")
    }

    let ambiguous = parseCategoryItems(dict["ambiguousCategories"] as? [[String: Any]] ?? [])
    let available = parseCategoryItems(dict["availableCategories"] as? [[String: Any]] ?? [])

    return VoiceExpenseDraftPayload(
      idempotencyKey: dict["idempotencyKey"] as? String ?? "voice:v1:\(UUID().uuidString)",
      rawUtterance: dict["rawUtterance"] as? String ?? utterance,
      amount: (dict["amount"] as? NSNumber)?.doubleValue,
      hasInvalidAmount: dict["hasInvalidAmount"] as? Bool ?? false,
      invalidAmountReason: dict["invalidAmountReason"] as? String,
      categoryHint: dict["categoryHint"] as? String,
      matchedCategory: dict["matchedCategory"] as? String,
      categoryMatchStatus: dict["categoryMatchStatus"] as? String ?? "unmatched",
      ambiguousCategories: ambiguous,
      availableCategories: available,
      paymentMethod: dict["paymentMethod"] as? String ?? "Cash",
      isPaymentMethodExplicit: dict["isPaymentMethodExplicit"] as? Bool ?? false,
      description: dict["description"] as? String ?? "",
      expenseDate: dict["expenseDate"] as? String ?? Self.todayIsoDate(),
      expenseTime: dict["expenseTime"] as? String,
      currencyCode: dict["currencyCode"] as? String ?? "INR",
      nextFollowUp: dict["nextFollowUp"] as? String ?? "amount",
      prompt: dict["prompt"] as? String ?? "How much did you spend?",
      confirmationSummary: dict["confirmationSummary"] as? String
    )
  }

  func saveExpense(_ payload: VoiceExpenseSavePayload) async throws -> VoiceExpenseSavedResult {
    var args: [String: Any] = [
      "idempotencyKey": payload.idempotencyKey,
      "rawUtterance": payload.rawUtterance,
      "amount": payload.amount,
      "category": payload.category,
      "paymentMethod": payload.paymentMethod,
      "description": payload.description,
      "expenseDate": payload.expenseDate,
      "confirmed": payload.confirmed,
    ]
    if let time = payload.expenseTime, !time.isEmpty {
      args["expenseTime"] = time
    }

    let raw = try await invokeFlutter(method: "saveExpense", arguments: args)
    guard let dict = raw as? [String: Any] else {
      throw VoiceBridgeError.invalidResponse("Unexpected response while saving expense.")
    }

    return VoiceExpenseSavedResult(
      id: dict["id"] as? String ?? "",
      amount: (dict["amount"] as? NSNumber)?.doubleValue ?? payload.amount,
      category: dict["category"] as? String ?? payload.category,
      paymentMethod: dict["paymentMethod"] as? String ?? payload.paymentMethod,
      expenseDate: dict["expenseDate"] as? String ?? payload.expenseDate
    )
  }

  private func parseCategoryItems(_ raw: [[String: Any]]) -> [VoiceExpenseCategoryItem] {
    raw.compactMap { item in
      guard let name = item["name"] as? String, !name.isEmpty else { return nil }
      let id = item["id"] as? String ?? name
      let isSystem = item["isSystem"] as? Bool ?? false
      return VoiceExpenseCategoryItem(id: id, name: name, isSystem: isSystem)
    }
  }

  private static func todayIsoDate() -> String {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter.string(from: Date())
  }

  private func invokeFlutter(method: String, arguments: Any?) async throws -> Any? {
    let channel = try await ensureActiveChannel()
    return try await withCheckedThrowingContinuation { continuation in
      DispatchQueue.main.async {
        channel.invokeMethod(method, arguments: arguments) { response in
          if let flutterError = response as? FlutterError {
            continuation.resume(throwing: Self.mapFlutterError(flutterError))
          } else if (response as? NSObject) === FlutterMethodNotImplemented {
            continuation.resume(
              throwing: VoiceBridgeError.bridgeUnavailable(
                "Haptic One voice bridge method \(method) is not available."
              )
            )
          } else {
            continuation.resume(returning: response)
          }
        }
      }
    }
  }

  @MainActor
  private func ensureActiveChannel() async throws -> FlutterMethodChannel {
    if let fg = foregroundChannel {
      return fg
    }
    if let hl = headlessChannel, isHeadlessReady {
      return hl
    }

    return try await withCheckedThrowingContinuation { continuation in
      readyContinuations.append(continuation)

      if headlessEngine == nil {
        let engine = FlutterEngine(name: "voice_expense_headless")
        let started = engine.run(withEntrypoint: "voiceExpenseBackgroundMain")
        if !started {
          let pending = readyContinuations
          readyContinuations.removeAll()
          for cont in pending {
            cont.resume(
              throwing: VoiceBridgeError.bridgeUnavailable(
                "Unable to start Haptic One background service."
              )
            )
          }
          return
        }

        GeneratedPluginRegistrant.register(with: engine)

        let channel = FlutterMethodChannel(
          name: Self.channelName,
          binaryMessenger: engine.binaryMessenger
        )
        channel.setMethodCallHandler { [weak self] call, result in
          self?.handleMethodCall(call, result: result)
        }

        headlessEngine = engine
        headlessChannel = channel

        DispatchQueue.main.asyncAfter(deadline: .now() + 15.0) { [weak self] in
          guard let self, !self.isHeadlessReady, !self.readyContinuations.isEmpty else {
            return
          }
          let timedOut = self.readyContinuations
          self.readyContinuations.removeAll()
          for cont in timedOut {
            cont.resume(
              throwing: VoiceBridgeError.bridgeUnavailable(
                "Haptic One took too long to initialize."
              )
            )
          }
        }
      }
    }
  }

  private static func mapFlutterError(_ error: FlutterError) -> VoiceBridgeError {
    let message = error.message ?? "An error occurred in Haptic One."
    switch error.code {
    case "AUTH_REQUIRED", "AUTH_EXPIRED", "PROFILE_NOT_FOUND":
      return .authenticationRequired(message)
    case "FORBIDDEN":
      return .forbidden(message)
    default:
      return .remoteError(message)
    }
  }

  // MARK: - MethodCallHandler (Dart -> Swift)

  private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "engineReady":
      DispatchQueue.main.async { [weak self] in
        guard let self else {
          result(nil)
          return
        }
        self.isHeadlessReady = true
        if let channel = self.headlessChannel {
          let waiters = self.readyContinuations
          self.readyContinuations.removeAll()
          for cont in waiters {
            cont.resume(returning: channel)
          }
        }
        result(true)
      }

    case "getPendingVoiceLaunch":
      if let pending = pendingLaunchPayload {
        pendingLaunchPayload = nil
        result(pending)
      } else {
        result(nil)
      }

    case "startVoiceRecognition":
      let args = call.arguments as? [String: Any]
      let localeId = args?["locale"] as? String ?? "en-IN"
      startSpeechRecognition(localeId: localeId, result: result)

    case "stopVoiceRecognition":
      stopSpeechRecognition(deliverTranscript: true)
      result(nil)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Native SFSpeechRecognizer for In-App Voice Entry

  private func startSpeechRecognition(localeId: String, result: @escaping FlutterResult) {
    stopSpeechRecognition(deliverTranscript: false)

    SFSpeechRecognizer.requestAuthorization { [weak self] authStatus in
      guard let self else { return }
      guard authStatus == .authorized else {
        DispatchQueue.main.async {
          result(
            FlutterError(
              code: "PERMISSION_DENIED",
              message: "Speech recognition permission is required. You can enable it in Settings or type your expense below.",
              details: nil
            )
          )
        }
        return
      }

      AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
        guard let self else { return }
        guard granted else {
          DispatchQueue.main.async {
            result(
              FlutterError(
                code: "MIC_PERMISSION_DENIED",
                message: "Microphone permission is required for voice entry.",
                details: nil
              )
            )
          }
          return
        }

        DispatchQueue.main.async {
          self.beginAudioCapture(localeId: localeId, result: result)
        }
      }
    }
  }

  private func beginAudioCapture(localeId: String, result: @escaping FlutterResult) {
    let recognizer = SFSpeechRecognizer(locale: Locale(identifier: localeId)) ?? SFSpeechRecognizer()
    guard let recognizer, recognizer.isAvailable else {
      result(
        FlutterError(
          code: "SPEECH_UNAVAILABLE",
          message: "Speech recognition is not available on this device right now. Please type your expense below.",
          details: nil
        )
      )
      return
    }

    let engine = AVAudioEngine()
    let audioSession = AVAudioSession.sharedInstance()

    do {
      try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
      try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
    } catch {
      result(
        FlutterError(
          code: "AUDIO_SESSION_ERROR",
          message: "Could not start microphone audio session.",
          details: nil
        )
      )
      return
    }

    let request = SFSpeechAudioBufferRecognitionRequest()
    request.shouldReportPartialResults = true

    let inputNode = engine.inputNode
    let recordingFormat = inputNode.outputFormat(forBus: 0)
    guard recordingFormat.sampleRate > 0 && recordingFormat.channelCount > 0 else {
      result(
        FlutterError(
          code: "NO_AUDIO_INPUT",
          message: "No active microphone input is available. Please type your expense below.",
          details: nil
        )
      )
      return
    }

    speechRecognizer = recognizer
    audioEngine = engine
    recognitionRequest = request
    activeSpeechResult = result
    latestTranscript = ""

    inputNode.removeTap(onBus: 0)
    inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
      request.append(buffer)
    }

    engine.prepare()
    do {
      try engine.start()
    } catch {
      stopSpeechRecognition(deliverTranscript: false)
      result(
        FlutterError(
          code: "AUDIO_ENGINE_ERROR",
          message: "Could not start audio engine for voice capture.",
          details: nil
        )
      )
      return
    }

    recognitionTask = recognizer.recognitionTask(with: request) { [weak self] speechResult, error in
      guard let self else { return }
      if let speechResult {
        self.latestTranscript = speechResult.bestTranscription.formattedString
        self.scheduleSilenceAutoFinish()
        if speechResult.isFinal {
          self.finishSpeechCapture(with: self.latestTranscript)
        }
      } else if error != nil {
        if !self.latestTranscript.isEmpty {
          self.finishSpeechCapture(with: self.latestTranscript)
        } else {
          self.finishSpeechCapture(withError: error!)
        }
      }
    }

    scheduleSilenceAutoFinish(timeout: 8.0)
  }

  private func scheduleSilenceAutoFinish(timeout: TimeInterval = 2.0) {
    speechTimeoutWorkItem?.cancel()
    let item = DispatchWorkItem { [weak self] in
      self?.stopSpeechRecognition(deliverTranscript: true)
    }
    speechTimeoutWorkItem = item
    DispatchQueue.main.asyncAfter(deadline: .now() + timeout, execute: item)
  }

  private func stopSpeechRecognition(deliverTranscript: Bool) {
    speechTimeoutWorkItem?.cancel()
    speechTimeoutWorkItem = nil

    if let engine = audioEngine, engine.isRunning {
      engine.stop()
      engine.inputNode.removeTap(onBus: 0)
    }
    recognitionRequest?.endAudio()
    recognitionTask?.cancel()

    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

    if deliverTranscript {
      finishSpeechCapture(with: latestTranscript)
    } else {
      if let pending = activeSpeechResult {
        activeSpeechResult = nil
        pending(
          FlutterError(
            code: "CANCELLED",
            message: "Voice listening cancelled.",
            details: nil
          )
        )
      }
      cleanupSpeechState()
    }
  }

  private func finishSpeechCapture(with transcript: String) {
    guard let callback = activeSpeechResult else { return }
    activeSpeechResult = nil
    cleanupSpeechState()
    let trimmed = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
    callback(trimmed.isEmpty ? nil : trimmed)
  }

  private func finishSpeechCapture(withError error: Error) {
    guard let callback = activeSpeechResult else { return }
    activeSpeechResult = nil
    cleanupSpeechState()
    callback(
      FlutterError(
        code: "SPEECH_ERROR",
        message: error.localizedDescription,
        details: nil
      )
    )
  }

  private func cleanupSpeechState() {
    speechTimeoutWorkItem?.cancel()
    speechTimeoutWorkItem = nil
    if let engine = audioEngine {
      if engine.isRunning { engine.stop() }
      engine.inputNode.removeTap(onBus: 0)
    }
    audioEngine = nil
    recognitionRequest = nil
    recognitionTask = nil
    speechRecognizer = nil
  }
}
