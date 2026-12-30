import 'package:bizos/features/subscription/presentation/widgets/plan_feature_item.dart';
import 'package:material_ui/material_ui.dart';

/// Displays a vertical list of PlanFeatureItem rows inside a SubscriptionPlanCard.
class PlanFeatureList extends StatelessWidget {
  final List<PlanFeatureData> features;

  const PlanFeatureList({super.key, required this.features});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: features
          .map(
            (feature) => PlanFeatureItem(
              label: feature.label,
              isIncluded: feature.isIncluded,
            ),
          )
          .toList(),
    );
  }
}
