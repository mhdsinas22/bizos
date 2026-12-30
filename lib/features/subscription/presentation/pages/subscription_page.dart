import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/auth/data/models/user_model.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/subscription/domain/enities/subscription.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:bizos/features/subscription/presentation/pages/compare_features_page.dart';
import 'package:bizos/features/subscription/presentation/widgets/billing_period_selector.dart';
import 'package:bizos/features/subscription/presentation/widgets/compare_features_card.dart';
import 'package:bizos/features/subscription/presentation/widgets/current_plan_card.dart';
import 'package:bizos/features/subscription/presentation/widgets/plan_feature_item.dart';
import 'package:bizos/features/subscription/presentation/widgets/premium_hero_section.dart';
import 'package:bizos/features/subscription/presentation/widgets/subscription_header.dart';
import 'package:bizos/features/subscription/presentation/widgets/subscription_plans_layout.dart';
import 'package:bizos/features/subscription/presentation/widgets/subscription_shimmer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Haptic One — Premium Subscription & Upgrade Screen.
/// Redesigned with generous spacing, clear SaaS visual hierarchy,
/// and responsive single-column mobile / two-column tablet+desktop plan cards.
class SubscriptionPage extends StatefulWidget {
  final bool showHeader;
  final VoidCallback? onUpgradePressed;
  final VoidCallback? onCompareFeaturesPressed;

  const SubscriptionPage({
    super.key,
    this.showHeader = true,
    this.onUpgradePressed,
    this.onCompareFeaturesPressed,
  });

  static const List<PlanFeatureData> freePlanFeatures = [
    PlanFeatureData(label: 'Personal expense tracking', isIncluded: true),
    PlanFeatureData(label: 'Personal tasks & reminders', isIncluded: false),
    PlanFeatureData(label: '1 business', isIncluded: true),
    PlanFeatureData(label: 'Staff management', isIncluded: false),
    PlanFeatureData(label: 'Business overview', isIncluded: false),
    PlanFeatureData(label: 'Basic reports', isIncluded: false),
    PlanFeatureData(label: 'Advanced analytics', isIncluded: false),
    PlanFeatureData(label: 'Business automation', isIncluded: false),
  ];

  static const List<PlanFeatureData> premiumPlanFeatures = [
    PlanFeatureData(label: 'Everything in Free', isIncluded: true),
    PlanFeatureData(label: 'Multiple businesses', isIncluded: true),
    PlanFeatureData(label: 'Staff management', isIncluded: true),
    PlanFeatureData(label: 'Business overview', isIncluded: true),
    PlanFeatureData(label: 'Advanced analytics', isIncluded: true),
    PlanFeatureData(label: 'Advanced reports', isIncluded: true),
    PlanFeatureData(label: 'Business automation', isIncluded: true),
    PlanFeatureData(label: 'Priority support', isIncluded: true),
  ];

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  BillingCycle _selectedCycle = BillingCycle.monthly;

  UserModel? _tryReadCurrentUser(BuildContext context) {
    try {
      return context.watch<AuthBloc>().state.user;
    } catch (_) {
      return null;
    }
  }

  void _handleUpgradePressed() {
    final billingCycle = _selectedCycle == BillingCycle.monthly
        ? 'monthly'
        : 'yearly';
    debugPrint('Upgrade clicked: $billingCycle');

    context.read<SubscriptionBloc>().add(
      PurchaseSubscriptionEvent(billingCycle: billingCycle),
    );
  }

  void _openCompareFeatures(BuildContext context) {
    if (widget.onCompareFeaturesPressed != null) {
      widget.onCompareFeaturesPressed!();
      return;
    }
    final isYearly = _selectedCycle == BillingCycle.yearly;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CompareFeaturesPage(
          premiumPriceText: isYearly ? '₹3,999' : '₹399',
          premiumPeriodSubtext: isYearly ? 'per year' : 'per month',
          onUpgradePressed: widget.onUpgradePressed,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<SubscriptionBloc>();

      bloc.add(const LoadSubscriptionEvent());
      bloc.add(const LoadStoreProductsEvent());
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBg : const Color(0xFFF8FAFC);
    final user = _tryReadCurrentUser(context);

    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth < 360 ? 16.0 : 20.0;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            if (widget.showHeader)
              SubscriptionHeader(
                user: user,
                subtitle: user != null && !user.isOwner
                    ? '${user.name} (${user.role})'
                    : 'Owner Console',
                showBackIfCanPop: true,
              ),
            BlocBuilder<SubscriptionBloc, SubscriptionState>(
              builder: (context, state) {
                switch (state.status) {
                  case SubscriptionStateStatus.initial:
                  case SubscriptionStateStatus.loading:
                    return const SubscriptionShimmer();
                  case SubscriptionStateStatus.loaded:
                    final subscription = state.subscription;
                    final bool isPremiumActive =
                        subscription?.hasPremiumAccess ?? false;
                    final bool isYearly = _selectedCycle == BillingCycle.yearly;

                    final String currentPlanTitle = isPremiumActive
                        ? "You're on Premium Plan"
                        : "You're on Free Plan";
                    final String currentPlanSubtitle = isPremiumActive
                        ? 'Unlimited businesses and all premium features unlocked.'
                        : 'Manage 1 business with basic features.';
                    final String currentPlanBadge = isPremiumActive
                        ? 'Premium Plan'
                        : 'Free Plan';

                    final String premiumPriceText = isYearly
                        ? '₹3,999'
                        : '₹399';
                    final String premiumPeriodLabel = isYearly
                        ? '/ year'
                        : '/ month';
                    final String premiumBillingCaption = isYearly
                        ? 'Billed once a year'
                        : 'Billed every month';

                    if (subscription == null) {
                      return const Center(child: Text('No subscription found'));
                    }
                    return Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async {
                          context.read<SubscriptionBloc>().add(
                            RefreshSubscriptionEvent(),
                          );
                        },
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            20,
                            horizontalPadding,
                            32,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 760),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const PremiumHeroSection(),
                                  const SizedBox(height: 20),
                                  CurrentPlanCard(
                                    title: currentPlanTitle,
                                    subtitle: currentPlanSubtitle,
                                    badgeLabel: currentPlanBadge,
                                  ),
                                  const SizedBox(height: 20),
                                  BillingPeriodSelector(
                                    selectedCycle: _selectedCycle,
                                    onCycleChanged: (cycle) {
                                      setState(() {
                                        _selectedCycle = cycle;
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 20),
                                  SubscriptionPlansLayout(
                                    isPremiumActive: isPremiumActive,
                                    premiumPriceText: premiumPriceText,
                                    premiumPeriodLabel: premiumPeriodLabel,
                                    premiumBillingCaption:
                                        premiumBillingCaption,
                                    onUpgradePressed: () {
                                      if (widget.onUpgradePressed != null) {
                                        widget.onUpgradePressed!();
                                      } else {
                                        _handleUpgradePressed();
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 20),
                                  CompareFeaturesCard(
                                    onTap: () => _openCompareFeatures(context),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  case SubscriptionStateStatus.error:
                    return Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Error: ${state.errorMessage}'),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () {
                                context.read<SubscriptionBloc>().add(
                                  const RefreshSubscriptionEvent(),
                                );
                              },
                              child: Text("Retry"),
                            ),
                          ],
                        ),
                      ),
                    );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
