import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/auth/data/models/user_model.dart';
import 'package:bizos/features/task/data/models/task_model.dart';
import 'package:bizos/features/task/presentation/bloc/business_task_bloc.dart';
import 'package:bizos/features/task/presentation/bloc/business_task_event.dart';
import 'package:bizos/features/task/presentation/bloc/business_task_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/widgets/empty_state.dart';
import 'package:bizos/features/task/presentation/widgets/task_card.dart';

class StaffTaskScreen extends StatefulWidget {
  const StaffTaskScreen({super.key});

  @override
  State<StaffTaskScreen> createState() => _StaffTaskScreenState();
}

class _StaffTaskScreenState extends State<StaffTaskScreen> {
  String _selectedStatusFilter = 'All';

  @override
  void initState() {
    super.initState();
    // Fetch staff tasks globally on load
    context.read<BusinessTaskBloc>().add(FetchAllTasksEvent());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final authState = context.watch<AuthBloc>().state;
    final user = authState.user;

    if (user == null) {
      return const Center(child: Text('User not authenticated'));
    }

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20.0, 24.0, 20.0, 16.0),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              border: Border(
                bottom: BorderSide(
                  color: theme.brightness == Brightness.dark
                      ? AppTheme.darkBorder
                      : AppTheme.lightBorder,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Tasks',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Keep track of your assigned checklist items',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.textTheme.bodyMedium?.color?.withValues(
                      alpha: 0.6,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Status Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: ['All', 'Pending', 'Completed', 'Missed'].map((status) {
                final isSelected = _selectedStatusFilter == status;
                Color chipColor;
                if (status == 'Completed') {
                  chipColor = const Color(0xFF10B981);
                } else if (status == 'Missed') {
                  chipColor = const Color(0xFFEF4444);
                } else if (status == 'Pending') {
                  chipColor = const Color(0xFFF59E0B);
                } else {
                  chipColor = AppTheme.primaryColor;
                }

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(
                      status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected ? Colors.white : null,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: chipColor,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedStatusFilter = status;
                        });
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // Task List View
          Expanded(
            child: BlocBuilder<BusinessTaskBloc, BusinessTaskState>(
              builder: (context, state) {
                if (state is BusinessTaskLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is BusinessTaskError) {
                  return Center(
                    child: Text(
                      'Error: ${state.message}',
                      style: const TextStyle(color: AppTheme.error),
                    ),
                  );
                }

                if (state is BusinessTaskLoaded) {
                  // Filter defensively to only show tasks assigned to this staff member
                  var assignedTasks = state.tasks
                      .where((t) => t.assignedto == user.id)
                      .toList();

                  if (_selectedStatusFilter == 'Pending') {
                    assignedTasks = assignedTasks
                        .where((t) => t.isPending)
                        .toList();
                  } else if (_selectedStatusFilter == 'Completed') {
                    assignedTasks = assignedTasks
                        .where((t) => t.isCompleted)
                        .toList();
                  } else if (_selectedStatusFilter == 'Missed') {
                    assignedTasks = assignedTasks
                        .where((t) => t.isMissed)
                        .toList();
                  }

                  if (assignedTasks.isEmpty) {
                    return const EmptyState(
                      icon: Icons.checklist,
                      title: 'No Tasks Found',
                      message:
                          'You currently do not have any tasks matching this status filter.',
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<BusinessTaskBloc>().add(
                        FetchAllTasksEvent(),
                      );
                    },
                    child: ListView.separated(
                      padding: const EdgeInsets.all(20.0),
                      itemCount: assignedTasks.length,
                      separatorBuilder: (_, e) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final t = assignedTasks[index];
                        return _buildStaffTaskCard(
                          t,
                          user,
                          state.userNames,
                          state.businessNames,
                        );
                      },
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffTaskCard(
    TaskModel t,
    UserModel user,
    Map<String, String> userNames,
    Map<String, String> businessNames,
  ) {
    return TaskCard(
      task: t,
      currentUser: user,
      userNames: userNames,
      businessNames: businessNames,
      isOwnerView: false,
      onMarkComplete: t.canMarkComplete
          ? () {
              context.read<BusinessTaskBloc>().add(
                ToggleBusinessTaskStatusEvent(t),
              );
            }
          : null,
      onResolveCompletedLate: () {
        context.read<BusinessTaskBloc>().add(
          ResolveMissedBusinessTaskEvent(t, outcomeStatus: 'Completed Late'),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task marked as Completed Late.'),
            backgroundColor: Color(0xFF10B981),
            duration: Duration(seconds: 2),
          ),
        );
      },
      onResolveNotCompleted: () {
        context.read<BusinessTaskBloc>().add(
          ResolveMissedBusinessTaskEvent(t, outcomeStatus: 'Not Completed'),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task marked as Not Completed.'),
            backgroundColor: Color(0xFFEF4444),
            duration: Duration(seconds: 2),
          ),
        );
      },
    );
  }
}
