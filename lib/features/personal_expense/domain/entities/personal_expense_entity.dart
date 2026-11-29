import 'package:equatable/equatable.dart';

class PersonalExpenseEntity extends Equatable {
  final String id;
  final String ownerId;
  final double amount;
  final String category;
  final String paymentMethod;
  final String description;
  final DateTime expenseDate;

  /// Optional time of day ("HH:mm:ss"). Set for imported expenses whose
  /// source carried a time; manual expenses leave it null.
  final String? expenseTime;
  final DateTime createdAt;

  const PersonalExpenseEntity({
    required this.id,
    required this.ownerId,
    required this.amount,
    required this.category,
    this.paymentMethod = 'Cash',
    required this.description,
    required this.expenseDate,
    this.expenseTime,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    ownerId,
    amount,
    category,
    paymentMethod,
    description,
    expenseDate,
    expenseTime,
    createdAt,
  ];
}
