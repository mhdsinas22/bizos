import 'package:bizos/features/personal_expense/data/datasource/personal_expense_remote_datasource.dart';
import 'package:bizos/features/personal_expense/data/repository/personal_expense_repository_impl.dart';
import 'package:bizos/features/personal_expense/domain/repository/personal_expense_repository.dart';
import 'package:bizos/features/voice_expense/data/datasources/voice_expense_native_bridge.dart';
import 'package:bizos/features/voice_expense/domain/services/category_matcher.dart';
import 'package:bizos/features/voice_expense/domain/services/voice_expense_parser.dart';
import 'package:bizos/features/voice_expense/domain/usecases/parse_voice_expense_usecase.dart';
import 'package:bizos/features/voice_expense/domain/usecases/save_voice_expense_usecase.dart';
import 'package:bizos/features/voice_expense/presentation/bloc/voice_expense_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void registerVoiceExpenseDependencies(
  GetIt getIt, {
  void Function(String userId)? onExpenseSavedFromNative,
}) {
  if (!getIt.isRegistered<PersonalExpenseRemoteDatasource>()) {
    getIt.registerLazySingleton<PersonalExpenseRemoteDatasource>(
      () => PersonalExpenseRemoteDatasourceImpl(
        supabaseClient: getIt<SupabaseClient>(),
      ),
    );
  }

  if (!getIt.isRegistered<PersonalExpenseRepository>()) {
    getIt.registerLazySingleton<PersonalExpenseRepository>(
      () => PersonalExpenseRepositoryImpl(
        remoteDataSource: getIt<PersonalExpenseRemoteDatasource>(),
      ),
    );
  }

  if (!getIt.isRegistered<VoiceExpenseParser>()) {
    getIt.registerLazySingleton<VoiceExpenseParser>(() => VoiceExpenseParser());
  }

  if (!getIt.isRegistered<CategoryMatcher>()) {
    getIt.registerLazySingleton<CategoryMatcher>(() => CategoryMatcher());
  }

  if (!getIt.isRegistered<ParseVoiceExpenseUseCase>()) {
    getIt.registerLazySingleton<ParseVoiceExpenseUseCase>(
      () => ParseVoiceExpenseUseCase(
        repository: getIt<PersonalExpenseRepository>(),
        parser: getIt<VoiceExpenseParser>(),
        categoryMatcher: getIt<CategoryMatcher>(),
      ),
    );
  }

  if (!getIt.isRegistered<SaveVoiceExpenseUseCase>()) {
    getIt.registerLazySingleton<SaveVoiceExpenseUseCase>(
      () => SaveVoiceExpenseUseCase(
        repository: getIt<PersonalExpenseRepository>(),
      ),
    );
  }

  if (!getIt.isRegistered<VoiceExpenseNativeBridge>()) {
    getIt.registerLazySingleton<VoiceExpenseNativeBridge>(
      () => VoiceExpenseNativeBridge(
        supabaseClientProvider: () => getIt<SupabaseClient>(),
        repositoryProvider: () => getIt<PersonalExpenseRepository>(),
        parseUseCaseProvider: () => getIt<ParseVoiceExpenseUseCase>(),
        saveUseCaseProvider: () => getIt<SaveVoiceExpenseUseCase>(),
        onExpenseSavedFromNative: onExpenseSavedFromNative,
      ),
    );
  }

  if (!getIt.isRegistered<VoiceExpenseBloc>()) {
    getIt.registerFactory<VoiceExpenseBloc>(
      () => VoiceExpenseBloc(
        repository: getIt<PersonalExpenseRepository>(),
        parseUseCase: getIt<ParseVoiceExpenseUseCase>(),
        saveUseCase: getIt<SaveVoiceExpenseUseCase>(),
        nativeBridge: getIt<VoiceExpenseNativeBridge>(),
      ),
    );
  }
}
