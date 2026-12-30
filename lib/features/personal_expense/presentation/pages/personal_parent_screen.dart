import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/money_management/presentation/bloc/money_management_event.dart';
import 'package:bizos/features/money_management/presentation/bloc/personal_money_management_bloc.dart';
import 'package:bizos/features/money_management/presentation/pages/money_management_dashboard.dart';
import 'package:bizos/features/personal_expense/presentation/pages/personal_expense_page.dart';
import 'package:bizos/features/personal_life/presentation/pages/personal_life_dashboard_page.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_segment_tab_button.dart';
import 'package:bizos/features/subscription/domain/enities/subscription_access.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PersonalParentScreen extends StatefulWidget {
  const PersonalParentScreen({super.key});

  @override
  State<PersonalParentScreen> createState() => PersonalParentScreenState();
}

class PersonalParentScreenState extends State<PersonalParentScreen> {
  int _selectedIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthBloc>().state;
      final userId = authState.user?.id ?? '';
      if (userId.isNotEmpty) {
        context.read<PersonalMoneyManagementBloc>().add(
          WatchTransactionsEvent(userId: userId),
        );
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onSegmentTapped(int index) {
    if (_selectedIndex == index) return;
    HapticFeedback.lightImpact();
    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final subscription = context.watch<SubscriptionBloc>().state.subscription;
    final isPersonalTodoUnlocked = SubscriptionAccess.canAccessPersonalTodo(
      subscription,
    );

    return Column(
      children: [
        // Top Pill-style Segmented Control Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: theme.scaffoldBackgroundColor,
          child: Container(
            height: 48,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark ? AppTheme.darkBorder : const Color(0xFFE2E8F0),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                PersonalSegmentTabButton(
                  label: 'To-Do',
                  icon: Icons.check_circle_outline_rounded,
                  isSelected: _selectedIndex == 0,
                  isLocked: !isPersonalTodoUnlocked,
                  onTap: () => _onSegmentTapped(0),
                ),
                PersonalSegmentTabButton(
                  label: 'Expenses',
                  icon: Icons.receipt_long_rounded,
                  isSelected: _selectedIndex == 1,
                  onTap: () => _onSegmentTapped(1),
                ),
                PersonalSegmentTabButton(
                  label: 'Money',
                  icon: Icons.account_balance_wallet_rounded,
                  isSelected: _selectedIndex == 2,
                  onTap: () => _onSegmentTapped(2),
                ),
              ],
            ),
          ),
        ),

        // Body Page View with kept state
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              if (_selectedIndex != index) {
                HapticFeedback.selectionClick();
                setState(() {
                  _selectedIndex = index;
                });
              }
            },
            physics: const BouncingScrollPhysics(),
            children: const [
              PersonalLifeDashboardPage(),
              PersonalExpensePage(),
              MoneyManagementDashboard(businessId: null),
            ],
          ),
        ),
      ],
    );
  }
}
