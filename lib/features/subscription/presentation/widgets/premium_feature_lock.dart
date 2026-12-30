import 'package:material_ui/material_ui.dart';

class PremiumFeatureLock extends StatelessWidget {
  final Widget child;
  final bool isLocked;
  final VoidCallback onUpgrade;
  final Axis direction;

  const PremiumFeatureLock({
    super.key,
    required this.child,
    required this.isLocked,
    required this.onUpgrade,
    this.direction = Axis.vertical,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLocked)
          Positioned.fill(
            child: Material(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onUpgrade,
                child: Center(
                  child: direction == Axis.horizontal
                      ? _buildHorizontalContent()
                      : _buildVerticalContent(),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVerticalContent() {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.lock_outline_rounded, size: 25),
        SizedBox(height: 6),
        Text('Premium Feature', style: TextStyle(fontWeight: FontWeight.w600)),
        SizedBox(height: 4),
        Text('Upgrade to unlock'),
      ],
    );
  }

  Widget _buildHorizontalContent() {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.lock_outline_rounded, size: 22),
        SizedBox(width: 10),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Premium Feature',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text('Upgrade to unlock'),
            ],
          ),
        ),
        SizedBox(width: 10),
        Icon(Icons.arrow_forward_ios_rounded, size: 15),
      ],
    );
  }
}
