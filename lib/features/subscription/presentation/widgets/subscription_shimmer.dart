import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

class SubscriptionShimmer extends StatelessWidget {
  const SubscriptionShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.grey.shade800 : Colors.grey.shade300;
    final highlightColor = isDark ? Colors.grey.shade700 : Colors.grey.shade100;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _skeletonBox(height: 110, radius: 16),
              const SizedBox(height: 24),

              _skeletonBox(width: 160, height: 22),
              const SizedBox(height: 16),

              _skeletonBox(height: 48, radius: 12),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _skeletonBox(height: 80, radius: 16)),
                  const SizedBox(width: 12),
                  Expanded(child: _skeletonBox(height: 80, radius: 16)),
                ],
              ),
              const SizedBox(height: 28),
              Align(
                alignment: AlignmentGeometry.centerRight,
                child: _skeletonBox(width: 100, height: 22),
              ),
              const SizedBox(height: 16),
              _skeletonBox(height: 300, radius: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _skeletonBox({
    double? width,
    required double height,
    double radius = 8,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
