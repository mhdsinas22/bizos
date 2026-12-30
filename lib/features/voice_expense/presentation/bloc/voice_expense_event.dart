import 'package:equatable/equatable.dart';

abstract class VoiceExpenseEvent extends Equatable {
  const VoiceExpenseEvent();

  @override
  List<Object?> get props => [];
}

class VoiceExpenseStarted extends VoiceExpenseEvent {
  final String userId;
  final String? initialUtterance;
  final String currencyCode;

  const VoiceExpenseStarted({
    required this.userId,
    this.initialUtterance,
    this.currencyCode = 'INR',
  });

  @override
  List<Object?> get props => [userId, initialUtterance, currencyCode];
}

class VoiceListeningRequested extends VoiceExpenseEvent {
  const VoiceListeningRequested();
}

class VoiceListeningStopped extends VoiceExpenseEvent {
  const VoiceListeningStopped();
}

class VoiceUtteranceSubmitted extends VoiceExpenseEvent {
  final String utterance;

  const VoiceUtteranceSubmitted(this.utterance);

  @override
  List<Object?> get props => [utterance];
}

class VoiceAmountSubmitted extends VoiceExpenseEvent {
  final double amount;

  const VoiceAmountSubmitted(this.amount);

  @override
  List<Object?> get props => [amount];
}

class VoiceCategorySelected extends VoiceExpenseEvent {
  final String categoryName;

  const VoiceCategorySelected(this.categoryName);

  @override
  List<Object?> get props => [categoryName];
}

class VoicePaymentMethodChanged extends VoiceExpenseEvent {
  final String paymentMethod;

  const VoicePaymentMethodChanged(this.paymentMethod);

  @override
  List<Object?> get props => [paymentMethod];
}

class VoiceDateChanged extends VoiceExpenseEvent {
  final DateTime expenseDate;

  const VoiceDateChanged(this.expenseDate);

  @override
  List<Object?> get props => [expenseDate];
}

class VoiceExpenseConfirmed extends VoiceExpenseEvent {
  const VoiceExpenseConfirmed();
}

class VoiceExpenseCancelled extends VoiceExpenseEvent {
  const VoiceExpenseCancelled();
}

class VoiceExpenseReset extends VoiceExpenseEvent {
  const VoiceExpenseReset();
}
