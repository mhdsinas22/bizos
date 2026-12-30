import 'package:bizos/features/shortcut/presentation/pages/quick_add_onboarding_page.dart';
import 'package:material_ui/material_ui.dart';

class ExpenseSuccessPage extends StatelessWidget {
  const ExpenseSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const QuickAddOnboardingPage(initialStep: 11);
  }
}
