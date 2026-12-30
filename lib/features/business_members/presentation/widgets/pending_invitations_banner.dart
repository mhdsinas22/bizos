import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_state.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_bloc.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_event.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_state.dart';
import 'package:bizos/features/business_members/presentation/screens/pending_invitations_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PendingInvitationsBanner extends StatefulWidget {
  const PendingInvitationsBanner({super.key});

  @override
  State<PendingInvitationsBanner> createState() =>
      _PendingInvitationsBannerState();
}

class _PendingInvitationsBannerState extends State<PendingInvitationsBanner> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<BusinessMemberBloc>().add(
        LoadInvitationsEvent(callerUserId: authState.user.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocBuilder<BusinessMemberBloc, BusinessMemberState>(
      builder: (context, state) {
        final invitations = state.myPendingInvitations;
        if (invitations.isEmpty) {
          return const SizedBox.shrink();
        }

        final first = invitations.first;
        final count = invitations.length;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [
                      AppTheme.primaryColor.withValues(alpha: 0.25),
                      AppTheme.primaryDarkColor.withValues(alpha: 0.18),
                    ]
                  : [
                      AppTheme.primaryColor.withValues(alpha: 0.12),
                      AppTheme.primaryColor.withValues(alpha: 0.05),
                    ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.primaryColor.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.mark_email_unread_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      count == 1
                          ? 'Business Invitation: ${first.businessName}'
                          : 'You have $count pending business invitations',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      count == 1
                          ? 'Invited by ${first.invitedByName} (${first.displayAccessLevel})'
                          : 'Tap to review permissions and accept or decline',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PendingInvitationsScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Review',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
