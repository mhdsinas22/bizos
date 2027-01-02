import 'dart:async';

import 'package:bizos/core/di/injection.dart';
import 'package:bizos/core/utils/app_logger.dart';
import 'package:bizos/features/attachments/data/datasources/attachment_remote_datasource_impl.dart';
import 'package:bizos/features/attachments/data/repositories/attachment_repository_impl.dart';
import 'package:bizos/features/attachments/domain/repositories/attachment_repository.dart';
import 'package:bizos/features/currency/domain/repositories/currency_repository.dart';
import 'package:bizos/features/currency/presentation/bloc/currency_bloc.dart';
import 'package:bizos/features/currency/presentation/bloc/currency_event.dart';
import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/theme/theme_bloc.dart';
import 'package:bizos/features/auth/domain/repositories/auth_repository.dart';
import 'package:bizos/features/customers/data/datasources/customer_remote_datasource.dart';
import 'package:bizos/features/customers/data/repositories/customer_repository_impl.dart';
import 'package:bizos/features/customers/domain/repositories/customer_repository.dart';
import 'package:bizos/features/customers/presentation/bloc/customer_bloc.dart';
import 'package:bizos/features/habits/data/datasources/habits_remote_datasource_impl.dart';
import 'package:bizos/features/products_services/data/datasources/product_service_remote_datasource.dart';
import 'package:bizos/features/products_services/data/repositories/product_service_repository_impl.dart';
import 'package:bizos/features/products_services/domain/repositories/product_service_repository.dart';
import 'package:bizos/features/products_services/presentation/bloc/product_service_bloc.dart';
import 'package:bizos/features/invoice_settings/data/datasources/invoice_settings_remote_datasource.dart';
import 'package:bizos/features/invoice_settings/data/repositories/invoice_settings_repository_impl.dart';
import 'package:bizos/features/invoice_settings/domain/repositories/invoice_settings_repository.dart';
import 'package:bizos/features/invoice_settings/presentation/bloc/invoice_settings_bloc.dart';
import 'package:bizos/features/invoices/data/datasources/invoice_remote_datasource.dart';
import 'package:bizos/features/invoices/data/repositories/invoice_repository_impl.dart';
import 'package:bizos/features/invoices/domain/repositories/invoice_repository.dart';
import 'package:bizos/features/invoices/presentation/bloc/invoice_bloc.dart';
import 'package:bizos/features/invoice_payments/data/datasources/invoice_payment_remote_datasource.dart';
import 'package:bizos/features/invoice_payments/data/repositories/invoice_payment_repository_impl.dart';
import 'package:bizos/features/invoice_payments/domain/repositories/invoice_payment_repository.dart';
import 'package:bizos/features/invoice_payments/presentation/bloc/invoice_payment_bloc.dart';
import 'package:bizos/features/business/data/datasources/business_remote_datasource_impl.dart';
import 'package:bizos/features/contacts/data/datasoucres/contact_local_datasource_impl.dart';
import 'package:bizos/features/contacts/data/repositories/contact_repositories_impl.dart';
import 'package:bizos/features/contacts/domain/usecases/pick_contact.dart';
import 'package:bizos/features/contacts/presentation/bloc/contact_bloc.dart';
import 'package:bizos/features/finance/data/datasoucre/expense_remote_datasource_impl.dart';
import 'package:bizos/features/finance/data/datasoucre/income_remote_datasource_impl.dart';
import 'package:bizos/features/finance/presentation/bloc/finance_bloc.dart';
import 'package:bizos/features/notifications/data/datasource/notifications_remote_datasource_impl.dart';
import 'package:bizos/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:bizos/features/notifications/domain/usecases/save_fcm_token.dart';
import 'package:bizos/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:bizos/features/shortcut/core/shortcut_constants.dart';
import 'package:bizos/features/shortcut/domain/repositories/shortcut_repository.dart';
import 'package:bizos/features/shortcut/domain/usecases/pair_shortcut.dart';
import 'package:bizos/features/shortcut/domain/usecases/verify_shortcut_pairing_code.dart';
import 'package:bizos/features/shortcut/presentation/bloc/shortcut_bloc.dart';
import 'package:bizos/features/shortcut/presentation/bloc/shortcut_event.dart';
import 'package:bizos/features/shortcut/presentation/bloc/shortcut_pair_bloc.dart';
import 'package:bizos/features/shortcut/presentation/pages/quick_add_onboarding_page.dart';
import 'package:bizos/features/splash/presentation/splash_screen.dart';
import 'package:bizos/features/staff/data/datasource/staff_remote_datasouceimpl.dart';
import 'package:bizos/features/dashboard/data/datasource/dashboard_remote_datasoucre_impl.dart';
import 'package:bizos/features/business/domain/repo/business_repository.dart';
import 'package:bizos/features/business/data/repositories/business_repository_impl.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:bizos/features/task/data/datasource/task_remote_datasource_impl.dart';
import 'package:bizos/features/task/presentation/bloc/task_bloc.dart';
import 'package:bizos/features/task/domain/repositories/task_repository.dart';
import 'package:bizos/features/task/data/repositories/task_repository_impl.dart';
import 'package:bizos/features/finance/domain/repositories/income_repository.dart';
import 'package:bizos/features/finance/data/repositories/income_repository_impl.dart';
import 'package:bizos/features/finance/domain/repositories/expense_repository.dart';
import 'package:bizos/features/finance/data/repositories/expense_repository_impl.dart';
import 'package:bizos/features/finance/data/datasoucre/category_remote_datasource_impl.dart';
import 'package:bizos/features/finance/data/repositories/category_repository_impl.dart';
import 'package:bizos/features/finance/domain/repositories/category_repository.dart';
import 'package:bizos/features/finance/presentation/bloc/category_bloc.dart';
import 'package:bizos/features/staff/domain/repo/staff_repository.dart';
import 'package:bizos/features/staff/data/repo/staff_repository_impl.dart';
import 'package:bizos/features/dashboard/domain/repo/dashboard_repository.dart';
import 'package:bizos/features/dashboard/data/repo/dashboard_repository_impl.dart';
import 'package:bizos/features/reports/data/datasource/report_remote_datasourceimpl.dart';
import 'package:bizos/features/reports/domain/repo/report_repository.dart';
import 'package:bizos/features/reports/data/repo/report_repository_impl.dart';
import 'package:bizos/features/reports/domain/usecases/get_whole_business_analytics_usecase.dart';
import 'package:bizos/features/reports/presentation/bloc/whole_business_analytics_bloc.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_state.dart'
    as app_auth;
import 'package:bizos/features/personal_expense/presentation/bloc/personal_expense_event.dart';
import 'package:bizos/features/voice_expense/data/datasources/voice_expense_native_bridge.dart';
import 'package:bizos/features/voice_expense/domain/usecases/parse_voice_expense_usecase.dart';
import 'package:bizos/features/voice_expense/domain/usecases/save_voice_expense_usecase.dart';
import 'package:bizos/features/voice_expense/presentation/bloc/voice_expense_bloc.dart';
import 'package:bizos/features/voice_expense/presentation/pages/voice_expense_assistant_page.dart';
import 'package:bizos/features/business/presentation/bloc/business_bloc.dart';
import 'package:bizos/features/staff/presentation/bloc/staff_bloc.dart';
import 'package:bizos/features/personal_expense/data/datasource/personal_expense_remote_datasource.dart';
import 'package:bizos/features/personal_expense/data/datasource/personal_expense_import_remote_datasource.dart';
import 'package:bizos/features/personal_expense/data/repository/personal_expense_import_repository_impl.dart';
import 'package:bizos/features/personal_expense/domain/repository/personal_expense_import_repository.dart';
import 'package:bizos/features/personal_expense/domain/repository/personal_expense_repository.dart';
import 'package:bizos/features/personal_expense/data/repository/personal_expense_repository_impl.dart';
import 'package:bizos/features/personal_expense/domain/usecases/add_personal_expense_usecase.dart';
import 'package:bizos/features/personal_expense/domain/usecases/update_personal_expense_usecase.dart';
import 'package:bizos/features/personal_expense/domain/usecases/delete_personal_expense_usecase.dart';
import 'package:bizos/features/personal_expense/domain/usecases/get_personal_expenses_usecase.dart';
import 'package:bizos/features/personal_expense/domain/usecases/get_filtered_expenses_usecase.dart';
import 'package:bizos/features/personal_expense/domain/usecases/get_category_analytics_usecase.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/personal_expense_bloc.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/personal_expense_category_bloc.dart';
import 'package:bizos/features/personal_life/data/datasources/personal_life_local_datasource.dart';
import 'package:bizos/features/personal_life/data/repositories/personal_life_repository_impl.dart';
import 'package:bizos/features/personal_life/domain/repositories/personal_life_repository.dart';
import 'package:bizos/features/personal_life/domain/usecases/get_personal_life_overview_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_diary_entries_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_habits_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_personal_preferences_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_time_marks_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_water_intake_usecase.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_bloc.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_event.dart';
import 'package:bizos/features/habits/data/repositories/habits_repository_impl.dart';
import 'package:bizos/features/habits/domain/repositories/habits_repository.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:bizos/features/ai/data/datasource/ai_remote_datasouce_impl.dart';
import 'package:bizos/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:bizos/features/ai/domain/repositories/ai_repository.dart';
import 'package:bizos/features/ai/domain/usecases/ask_ai_usecase.dart';
import 'package:bizos/features/ai/presentation/bloc/ai_bloc.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:bizos/features/money_management/data/datasources/money_management_remote_datasource.dart';
import 'package:bizos/features/money_management/domain/repositories/money_management_repository.dart';
import 'package:bizos/features/money_management/data/repositories/money_management_repository_impl.dart';
import 'package:bizos/features/money_management/domain/usecases/watch_transactions_usecase.dart';
import 'package:bizos/features/money_management/domain/usecases/add_transaction_usecase.dart';
import 'package:bizos/features/money_management/domain/usecases/update_transaction_usecase.dart';
import 'package:bizos/features/money_management/domain/usecases/delete_transaction_usecase.dart';
import 'package:bizos/features/money_management/presentation/bloc/personal_money_management_bloc.dart';
import 'package:bizos/features/money_management/presentation/bloc/business_money_management_bloc.dart';
import 'package:bizos/features/activity/data/datasources/activity_remote_datasource.dart';
import 'package:bizos/features/activity/domain/repositories/activity_repository.dart';
import 'package:bizos/features/activity/data/repositories/activity_repository_impl.dart';
import 'package:bizos/features/activity/domain/usecases/get_activities.dart';
import 'package:bizos/features/activity/presentation/bloc/activity_bloc.dart';
import 'package:bizos/features/activity/presentation/bloc/activity_event.dart';
import 'package:bizos/features/business_members/data/datasources/business_member_remote_datasource.dart';
import 'package:bizos/features/business_members/data/repositories/business_member_repository_impl.dart';
import 'package:bizos/features/business_members/domain/repositories/business_member_repository.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class BizosApp extends StatelessWidget {
  final ThemeMode initialThemeMode;

  const BizosApp({super.key, this.initialThemeMode = ThemeMode.light});

  @override
  Widget build(BuildContext context) {
    final supabaseClient = Supabase.instance.client;
    final firebaseMessaging = FirebaseMessaging.instance;

    // Data Sources

    final businessDatasource = BusinessRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final taskDatasource = TaskRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final incomeDatasource = IncomeRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final expenseDatasource = ExpenseRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final staffDatasource = StaffRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final dashboardDatasource = DashboardRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final reportDatasource = ReportRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final personalExpenseDatasource = PersonalExpenseRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final moneyManagementDatasource = MoneyManagementRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final activityDatasource = ActivityRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final categoryDatasource = CategoryRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final attachmentDatasource = AttachmentRemoteDataSourceImpl(
      supabaseClient: supabaseClient,
    );
    final customerDatasource = CustomerRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final productServiceDatasource = ProductServiceRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final invoiceSettingsDatasource = InvoiceSettingsRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final invoiceDatasource = InvoiceRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final invoicePaymentDatasource = InvoicePaymentRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );
    final businessMemberDatasource = BusinessMemberRemoteDatasourceImpl(
      supabaseClient: supabaseClient,
    );

    final geminiModel = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: dotenv.env["GEMINI_API_KEY"] ?? "",
    );
    final aiDatasource = AiRemoteDatasouceImpl(geminiModel);

    // Repositories
    final customerRepo = CustomerRepositoryImpl(
      remoteDatasource: customerDatasource,
    );
    final productServiceRepo = ProductServiceRepositoryImpl(
      remoteDatasource: productServiceDatasource,
    );
    final invoiceSettingsRepo = InvoiceSettingsRepositoryImpl(
      remoteDatasource: invoiceSettingsDatasource,
    );
    final invoiceRepo = InvoiceRepositoryImpl(
      remoteDatasource: invoiceDatasource,
    );
    final invoicePaymentRepo = InvoicePaymentRepositoryImpl(
      remoteDatasource: invoicePaymentDatasource,
    );

    final attachmentRepo = AttachmentRepositoryImpl(
      remoteDataSource: attachmentDatasource,
    );
    final activityRepo = ActivityRepositoryImpl(
      activityRemoteDatasource: activityDatasource,
    );
    final categoryRepo = CategoryRepositoryImpl(
      remoteDatasource: categoryDatasource,
      activityRepository: activityRepo,
    );
    // final authRepo = AuthRepositoryImpl(
    //   authRemoteDataSource: authDatasource,
    //   shortcutRepository: GetIt<ShortcutRepository>(),
    // );
    final businessRepo = BusinessRepositoryImpl(
      businessRemoteDatasource: businessDatasource,
      activityRepository: activityRepo,
    );
    final taskRepo = TaskRepositoryImpl(
      taskRemoteDatasource: taskDatasource,
      activityRepository: activityRepo,
    );
    final incomeRepo = IncomeRepositoryImpl(
      incomeRemoteDatasource: incomeDatasource,
      activityRepository: activityRepo,
    );
    final expenseRepo = ExpenseRepositoryImpl(
      expenseRemoteDatasource: expenseDatasource,
      activityRepository: activityRepo,
    );
    final staffRepo = StaffRepositoryImpl(
      staffRemoteDatasource: staffDatasource,
      activityRepository: activityRepo,
    );
    final businessMemberRepo = BusinessMemberRepositoryImpl(
      remoteDatasource: businessMemberDatasource,
      activityRepository: activityRepo,
    );
    final dashboardRepo = DashboardRepositoryImpl(
      dashboardRemoteDatasource: dashboardDatasource,
    );
    final reportRepo = ReportRepositoryImpl(
      reportRemoteDatasource: reportDatasource,
    );
    final personalExpenseRepo = getIt.isRegistered<PersonalExpenseRepository>()
        ? getIt<PersonalExpenseRepository>()
        : PersonalExpenseRepositoryImpl(
            remoteDataSource: personalExpenseDatasource,
          );
    final personalExpenseImportRepo = PersonalExpenseImportRepositoryImpl(
      remoteDataSource: PersonalExpenseImportRemoteDatasourceImpl(
        supabaseClient: supabaseClient,
      ),
    );
    final moneyManagementRepo = MoneyManagementRepositoryImpl(
      remoteDatasource: moneyManagementDatasource,
      activityRepository: activityRepo,
    );
    final notificationsremotedatasouce = NotificationsRemoteDatasourceImpl(
      firebaseMessaging: firebaseMessaging,
      supabaseClient: supabaseClient,
    );
    final notificationRepo = NotificationRepositoryImpl(
      notificationsremotedatasouce,
    );
    final aiRepo = AiRepositoryImpl(aiDatasource);
    final askAiUsecase = AskAiUsecase(aiRepo);
    final contactDatasource = ContactLocalDatasourceImpl();
    final contactRepo = ContactRepositoriesImpl(contactDatasource);
    final pickContactUsecase = PickContact(contactRepo);
    final saveFcmTokenUsecase = SaveFcmToken(notificationRepo);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<CustomerRepository>(create: (_) => customerRepo),
        RepositoryProvider<ProductServiceRepository>(
          create: (_) => productServiceRepo,
        ),
        RepositoryProvider<InvoiceSettingsRepository>(
          create: (_) => invoiceSettingsRepo,
        ),
        RepositoryProvider<InvoiceRepository>(create: (_) => invoiceRepo),
        RepositoryProvider<InvoicePaymentRepository>(
          create: (_) => invoicePaymentRepo,
        ),
        RepositoryProvider<AttachmentRepository>(create: (_) => attachmentRepo),
        RepositoryProvider<ActivityRepository>(create: (_) => activityRepo),
        RepositoryProvider<AuthRepository>(
          create: (_) => getIt<AuthRepository>(),
        ),
        RepositoryProvider<AiRepository>(create: (_) => aiRepo),
        RepositoryProvider<BusinessRepository>(create: (_) => businessRepo),
        RepositoryProvider<TaskRepository>(create: (_) => taskRepo),
        RepositoryProvider<IncomeRepository>(create: (_) => incomeRepo),
        RepositoryProvider<ExpenseRepository>(create: (_) => expenseRepo),
        RepositoryProvider<StaffRepository>(create: (_) => staffRepo),
        RepositoryProvider<BusinessMemberRepository>(
          create: (_) => businessMemberRepo,
        ),
        RepositoryProvider<DashboardRepository>(create: (_) => dashboardRepo),
        RepositoryProvider<ReportRepository>(create: (_) => reportRepo),
        RepositoryProvider<PersonalExpenseRepository>(
          create: (_) => personalExpenseRepo,
        ),
        RepositoryProvider<PersonalExpenseImportRepository>(
          create: (_) => personalExpenseImportRepo,
        ),
        RepositoryProvider<MoneyManagementRepository>(
          create: (_) => moneyManagementRepo,
        ),
        RepositoryProvider<CategoryRepository>(create: (_) => categoryRepo),
        RepositoryProvider<CurrencyRepository>(
          create: (_) => getIt<CurrencyRepository>(),
        ),
        RepositoryProvider<PersonalLifeRepository>(
          create: (_) => getIt.isRegistered<PersonalLifeRepository>()
              ? getIt<PersonalLifeRepository>()
              : PersonalLifeRepositoryImpl(
                  localDataSource: PersonalLifeLocalDataSourceImpl(),
                ),
        ),
        RepositoryProvider<HabitsRepository>(
          create: (_) => getIt.isRegistered<HabitsRepository>()
              ? getIt<HabitsRepository>()
              : HabitsRepositoryImpl(
                  remoteDataSource: HabitsRemoteDataSourceImpl(
                    supabaseClient: supabaseClient,
                  ),
                ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<CurrencyBloc>(
            create: (_) => getIt<CurrencyBloc>()..add(LoadCurrenciesEvent()),
          ),
          BlocProvider<CustomerBloc>(
            create: (context) =>
                CustomerBloc(repository: context.read<CustomerRepository>()),
          ),
          BlocProvider<ProductServiceBloc>(
            create: (context) => ProductServiceBloc(
              repository: context.read<ProductServiceRepository>(),
            ),
          ),
          BlocProvider<InvoiceSettingsBloc>(
            create: (context) => InvoiceSettingsBloc(
              repository: context.read<InvoiceSettingsRepository>(),
            ),
          ),
          BlocProvider<InvoiceBloc>(
            create: (context) =>
                InvoiceBloc(repository: context.read<InvoiceRepository>()),
          ),
          BlocProvider<InvoicePaymentBloc>(
            create: (context) => InvoicePaymentBloc(
              repository: context.read<InvoicePaymentRepository>(),
            ),
          ),
          BlocProvider<CategoryBloc>(
            create: (context) =>
                CategoryBloc(repository: context.read<CategoryRepository>()),
          ),
          BlocProvider<ThemeBloc>(
            create: (_) =>
                ThemeBloc(initialMode: initialThemeMode)..add(LoadThemeEvent()),
          ),
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              authRepo: context.read<AuthRepository>(),
              saveFcmTokenUsecase: saveFcmTokenUsecase,
              shortcutRepository: getIt<ShortcutRepository>(),
            ),
          ),
          BlocProvider<BusinessBloc>(
            create: (context) =>
                BusinessBloc(context.read<BusinessRepository>()),
          ),
          BlocProvider<BusinessTaskBloc>(
            create: (context) => BusinessTaskBloc(
              context.read<TaskRepository>(),
              context.read<AuthBloc>(),
            ),
          ),
          BlocProvider<PersonalTaskBloc>(
            create: (context) => PersonalTaskBloc(
              context.read<TaskRepository>(),
              context.read<AuthBloc>(),
            ),
          ),
          BlocProvider<HabitsBloc>(
            create: (context) => getIt.isRegistered<HabitsBloc>()
                ? getIt<HabitsBloc>()
                : HabitsBloc(repository: context.read<HabitsRepository>()),
          ),
          BlocProvider<PersonalLifeBloc>(
            create: (context) {
              if (getIt.isRegistered<PersonalLifeBloc>()) {
                return getIt<PersonalLifeBloc>()
                  ..add(const LoadPersonalLifeEvent());
              }
              final repo = context.read<PersonalLifeRepository>();
              return PersonalLifeBloc(
                getOverviewUseCase: GetPersonalLifeOverviewUseCase(repo),
                manageHabitsUseCase: ManageHabitsUseCase(repo),
                manageWaterIntakeUseCase: ManageWaterIntakeUseCase(repo),
                manageDiaryEntriesUseCase: ManageDiaryEntriesUseCase(repo),
                manageTimeMarksUseCase: ManageTimeMarksUseCase(repo),
                managePreferencesUseCase: ManagePersonalPreferencesUseCase(
                  repo,
                ),
              )..add(const LoadPersonalLifeEvent());
            },
          ),
          BlocProvider<FinanceBloc>(
            create: (context) => FinanceBloc(
              incomeRepository: context.read<IncomeRepository>(),
              expenseRepository: context.read<ExpenseRepository>(),
            ),
          ),
          BlocProvider<StaffBloc>(
            create: (context) => StaffBloc(context.read<StaffRepository>()),
          ),
          BlocProvider<BusinessMemberBloc>(
            create: (context) => BusinessMemberBloc(
              repository: context.read<BusinessMemberRepository>(),
            ),
          ),
          BlocProvider<WholeBusinessAnalyticsBloc>(
            create: (context) => WholeBusinessAnalyticsBloc(
              getWholeBusinessAnalyticsUseCase:
                  GetWholeBusinessAnalyticsUseCase(
                    context.read<ReportRepository>(),
                  ),
            ),
          ),
          BlocProvider<PersonalExpenseBloc>(
            create: (context) => PersonalExpenseBloc(
              addUseCase: AddPersonalExpenseUseCase(
                repository: context.read<PersonalExpenseRepository>(),
              ),
              updateUseCase: UpdatePersonalExpenseUseCase(
                repository: context.read<PersonalExpenseRepository>(),
              ),
              deleteUseCase: DeletePersonalExpenseUseCase(
                repository: context.read<PersonalExpenseRepository>(),
              ),
              getUseCase: GetPersonalExpensesUseCase(
                repository: context.read<PersonalExpenseRepository>(),
              ),
              getFilteredUseCase: GetFilteredExpensesUseCase(
                repository: context.read<PersonalExpenseRepository>(),
              ),
              getAnalyticsUseCase: GetCategoryAnalyticsUseCase(
                repository: context.read<PersonalExpenseRepository>(),
              ),
            ),
          ),
          BlocProvider<PersonalExpenseCategoryBloc>(
            create: (context) => PersonalExpenseCategoryBloc(
              repository: context.read<PersonalExpenseRepository>(),
            ),
          ),
          BlocProvider<PersonalMoneyManagementBloc>(
            create: (context) => PersonalMoneyManagementBloc(
              watchTransactionsUseCase: WatchTransactionsUseCase(
                context.read<MoneyManagementRepository>(),
              ),
              addTransactionUseCase: AddTransactionUseCase(
                context.read<MoneyManagementRepository>(),
              ),
              updateTransactionUseCase: UpdateTransactionUseCase(
                context.read<MoneyManagementRepository>(),
              ),
              deleteTransactionUseCase: DeleteTransactionUseCase(
                context.read<MoneyManagementRepository>(),
              ),
            ),
          ),
          BlocProvider<BusinessMoneyManagementBloc>(
            create: (context) => BusinessMoneyManagementBloc(
              watchTransactionsUseCase: WatchTransactionsUseCase(
                context.read<MoneyManagementRepository>(),
              ),
              addTransactionUseCase: AddTransactionUseCase(
                context.read<MoneyManagementRepository>(),
              ),
              updateTransactionUseCase: UpdateTransactionUseCase(
                context.read<MoneyManagementRepository>(),
              ),
              deleteTransactionUseCase: DeleteTransactionUseCase(
                context.read<MoneyManagementRepository>(),
              ),
            ),
          ),
          BlocProvider<AiBloc>(create: (context) => AiBloc(askAiUsecase)),
          BlocProvider<ActivityBloc>(
            create: (context) => ActivityBloc(
              getActivities: GetActivities(context.read<ActivityRepository>()),
              authBloc: context.read<AuthBloc>(),
            )..add(FetchActivitiesEvent()),
          ),
          BlocProvider(create: (context) => ContactBloc(pickContactUsecase)),
          BlocProvider(
            create: (context) =>
                NotificationBloc(saveFcmTokenUsecase: saveFcmTokenUsecase),
          ),
          BlocProvider(
            create: (context) => ShortcutPairBloc(
              pairShortcut: getIt<PairShortcut>(),
              verifyShortcutPairingCode: getIt<VerifyShortcutPairingCode>(),
            ),
          ),
          BlocProvider(create: (context) => getIt<ShortcutBloc>()),
          BlocProvider(
            create: (context) =>
                getIt<SubscriptionBloc>()..add(LoadSubscriptionEvent()),
          ),
          BlocProvider<VoiceExpenseBloc>(
            create: (context) {
              if (getIt.isRegistered<VoiceExpenseBloc>()) {
                return getIt<VoiceExpenseBloc>();
              }
              final repo = context.read<PersonalExpenseRepository>();
              return VoiceExpenseBloc(
                repository: repo,
                parseUseCase: ParseVoiceExpenseUseCase(repository: repo),
                saveUseCase: SaveVoiceExpenseUseCase(repository: repo),
              );
            },
          ),
        ],
        child: BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, themeState) {
            return MaterialApp(
              title: 'Haptic One',
              navigatorKey: appNavigatorKey,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeState.themeMode,
              home: const AppStartupFlow(),
            );
          },
        ),
      ),
    );
  }
}

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class AppStartupFlow extends StatefulWidget {
  const AppStartupFlow({super.key});

  @override
  State<AppStartupFlow> createState() => _AppStartupFlowState();
}

class _AppStartupFlowState extends State<AppStartupFlow>
    with WidgetsBindingObserver {
  static const MethodChannel _shortcutChannel = MethodChannel(
    ShortcutConstants.methodChannelName,
  );

  Map<String, dynamic>? _pendingVoiceLaunch;
  StreamSubscription<String>? _nativeSaveSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setupShortcutBridgeListener();
    _setupVoiceExpenseBridge();
  }

  @override
  void dispose() {
    _nativeSaveSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAndRefreshSessionOnResume();
    }
  }

  Future<void> _checkAndRefreshSessionOnResume() async {
    try {
      final session = Supabase.instance.client.auth.currentSession;
      if (session != null && session.isExpired) {
        AppLogger.info(
          'App resumed with expired session, proactively refreshing token.',
        );
        await Supabase.instance.client.auth.refreshSession();
        AppLogger.info('Session successfully refreshed on resume.');
      }
    } catch (e) {
      AppLogger.warning('Failed to refresh session on app resume: $e');
    }
  }

  void _setupShortcutBridgeListener() {
    _shortcutChannel.setMethodCallHandler((call) async {
      if (call.method == 'onQuickAddTriggered') {
        final args = call.arguments as Map?;
        final amount = (args?['amount'] as num?)?.toDouble();
        final category = args?['category'] as String?;
        final note = args?['note'] as String?;
        final paymentMethod = args?['payment_method'] as String?;

        if (mounted) {
          context.read<ShortcutBloc>().add(
            DeepLinkQuickAddReceived(
              amount: amount,
              category: category,
              note: note,
              paymentMethod: paymentMethod,
            ),
          );

          appNavigatorKey.currentState?.push(
            MaterialPageRoute(
              builder: (_) => const QuickAddOnboardingPage(initialStep: 10),
            ),
          );
        }
      }
    });

    _shortcutChannel
        .invokeMethod<String>('getPendingDeepLink')
        .then((url) {
          if (url != null && url.contains('quick-add') && mounted) {
            appNavigatorKey.currentState?.push(
              MaterialPageRoute(
                builder: (_) => const QuickAddOnboardingPage(initialStep: 10),
              ),
            );
          }
        })
        .catchError((_) {});
  }

  void _setupVoiceExpenseBridge() {
    if (!getIt.isRegistered<VoiceExpenseNativeBridge>()) return;
    final bridge = getIt<VoiceExpenseNativeBridge>();
    bridge.initialize();
    bridge.setVoiceLaunchHandler(_handleVoiceLaunchPayload);
    _nativeSaveSubscription?.cancel();
    _nativeSaveSubscription = bridge.expenseSavedStream.listen((userId) {
      if (mounted && userId.isNotEmpty) {
        context.read<PersonalExpenseBloc>().add(LoadPersonalExpenses(userId));
      }
    });
    bridge.getPendingVoiceLaunch().then((payload) {
      if (payload != null && payload.isNotEmpty && mounted) {
        _handleVoiceLaunchPayload(payload);
      }
    });
  }

  void _handleVoiceLaunchPayload(Map<String, dynamic> payload) {
    if (!mounted) return;
    final authState = context.read<AuthBloc>().state;
    if (authState is! app_auth.AuthAuthenticated) {
      _pendingVoiceLaunch = payload;
      return;
    }
    _openVoiceExpensePage(payload);
  }

  void _openVoiceExpensePage(Map<String, dynamic> payload) {
    final query = (payload['query'] as String? ?? '').trim();
    final autoListen = payload['autoListen'] == true || query.isEmpty;
    appNavigatorKey.currentState?.push(
      VoiceExpenseAssistantPage.route(
        initialUtterance: query.isEmpty ? null : query,
        autoListenOnOpen: autoListen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, app_auth.AuthState>(
      listener: (context, authState) {
        if (authState is app_auth.AuthAuthenticated) {
          final pending = _pendingVoiceLaunch;
          if (pending != null) {
            _pendingVoiceLaunch = null;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _openVoiceExpensePage(pending);
            });
          }
        }
      },
      child: const SplashScreen(),
    );
  }
}
