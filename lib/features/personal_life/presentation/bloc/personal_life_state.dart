import 'package:bizos/features/personal_life/domain/entities/personal_life_overview_entity.dart';
import 'package:equatable/equatable.dart';

abstract class PersonalLifeState extends Equatable {
  const PersonalLifeState();

  @override
  List<Object?> get props => [];
}

class PersonalLifeInitial extends PersonalLifeState {
  const PersonalLifeInitial();
}

class PersonalLifeLoading extends PersonalLifeState {
  const PersonalLifeLoading();
}

class PersonalLifeLoaded extends PersonalLifeState {
  final PersonalLifeOverviewEntity overview;

  const PersonalLifeLoaded(this.overview);

  @override
  List<Object?> get props => [overview];
}

class PersonalLifeError extends PersonalLifeState {
  final String message;

  const PersonalLifeError(this.message);

  @override
  List<Object?> get props => [message];
}
