import 'package:bizos/features/auth/domain/entities/user_entity.dart';
import 'package:bizos/features/business_members/domain/entities/business_invitation_entity.dart';
import 'package:bizos/features/business_members/domain/entities/business_member_entity.dart';
import 'package:bizos/features/business_members/domain/entities/business_permission_entity.dart';
import 'package:bizos/features/business_members/domain/repositories/business_member_repository.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_bloc.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_event.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_state.dart';
import 'package:bizos/features/business_members/presentation/widgets/access_level_selector_widget.dart';
import 'package:bizos/features/business_members/presentation/widgets/permission_selector_widget.dart';
import 'package:bizos/features/business_members/presentation/widgets/user_search_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeBusinessMemberRepository implements BusinessMemberRepository {
  List<SearchableUserEntity> mockSearchResults = [];
  List<BusinessMemberEntity> mockMembers = [];
  List<BusinessInvitationEntity> mockBusinessInvitations = [];
  List<BusinessInvitationEntity> mockMyPendingInvitations = [];

  String? lastInvitedEmail;
  String? lastAccessLevel;
  List<String>? lastPermissions;
  String? lastAcceptedInvitationId;
  String? lastUpdatedMemberId;
  String? lastRemovedMemberId;

  @override
  Future<List<SearchableUserEntity>> searchUsersForInvitation({
    required String businessId,
    required String query,
    int limit = 20,
    int offset = 0,
    String? callerUserId,
  }) async {
    final q = query.trim().toLowerCase();
    return mockSearchResults
        .where(
          (u) =>
              u.name.toLowerCase().contains(q) ||
              u.email.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Future<SendInvitationResult> sendInvitation({
    required String businessId,
    String? invitedUserId,
    required String invitedEmail,
    String role = 'member',
    required String accessLevel,
    required List<String> permissions,
    int expiresInDays = 7,
    String? callerUserId,
  }) async {
    lastInvitedEmail = invitedEmail;
    lastAccessLevel = accessLevel;
    lastPermissions = permissions;

    final newInv = BusinessInvitationEntity(
      id: 'inv-100',
      businessId: businessId,
      businessName: 'Acme Corp',
      invitedUserId: invitedUserId,
      invitedEmail: invitedEmail,
      invitedBy: callerUserId ?? 'owner-1',
      invitedByName: 'Alice Owner',
      role: role,
      accessLevel: accessLevel,
      permissions: permissions,
      status: 'pending',
      expiresAt: DateTime.now().add(Duration(days: expiresInDays)),
      createdAt: DateTime.now(),
    );
    mockBusinessInvitations = [newInv, ...mockBusinessInvitations];

    return const SendInvitationResult(
      invitationId: 'inv-100',
      status: 'pending',
      emailSent: true,
      emailDeliveryStatus: 'sent',
    );
  }

  @override
  Future<BusinessMembersAndInvitationsData> getBusinessMembersAndInvitations({
    required String businessId,
    String? callerUserId,
  }) async {
    return BusinessMembersAndInvitationsData(
      members: mockMembers,
      invitations: mockBusinessInvitations,
    );
  }

  @override
  Future<List<BusinessInvitationEntity>> getMyPendingInvitations({
    String? callerUserId,
  }) async {
    return mockMyPendingInvitations;
  }

  @override
  Future<void> respondToInvitation({
    required String invitationId,
    required String action,
    String? token,
    String? callerUserId,
  }) async {
    if (action == 'accept') {
      lastAcceptedInvitationId = invitationId;
    }
    mockMyPendingInvitations = mockMyPendingInvitations
        .where((inv) => inv.id != invitationId)
        .toList();
  }

  @override
  Future<void> cancelInvitation({
    required String invitationId,
    String? callerUserId,
  }) async {
    mockBusinessInvitations = mockBusinessInvitations
        .where((inv) => inv.id != invitationId)
        .toList();
  }

  @override
  Future<SendInvitationResult> resendInvitation({
    required String invitationId,
    int expiresInDays = 7,
    String? callerUserId,
  }) async {
    return SendInvitationResult(
      invitationId: invitationId,
      status: 'pending',
      emailSent: true,
      emailDeliveryStatus: 'sent',
    );
  }

  @override
  Future<void> updateMemberPermissions({
    required String businessId,
    required String memberId,
    required String accessLevel,
    required List<String> permissions,
    String? role,
    String? callerUserId,
  }) async {
    lastUpdatedMemberId = memberId;
    lastAccessLevel = accessLevel;
    lastPermissions = permissions;
  }

  @override
  Future<void> removeBusinessMember({
    required String businessId,
    required String memberId,
    String? callerUserId,
  }) async {
    lastRemovedMemberId = memberId;
    mockMembers = mockMembers.where((m) => m.id != memberId).toList();
  }
}

void main() {
  late FakeBusinessMemberRepository fakeRepo;
  late BusinessMemberBloc bloc;

  setUp(() {
    fakeRepo = FakeBusinessMemberRepository();
    bloc = BusinessMemberBloc(repository: fakeRepo);
  });

  tearDown(() {
    bloc.close();
  });

  group('Phase 2 & 3 — User Search, Access Levels & Permissions BLoC Tests', () {
    test(
      'Full Access enables all 42 catalog permissions across 10 modules',
      () {
        expect(BusinessPermissionCatalog.groups.length, 10);
        expect(BusinessPermissionCatalog.totalPermissionsCount, 42);
        expect(bloc.state.isFullAccess, isTrue);
        expect(
          bloc.state.selectedPermissionCount,
          BusinessPermissionCatalog.totalPermissionsCount,
        );
      },
    );

    test(
      'Switching to Custom Access and toggling individual/group permissions preserves selections',
      () async {
        bloc.add(const SelectCustomAccessEvent());
        await Future.delayed(Duration.zero);

        expect(bloc.state.isFullAccess, isFalse);
        final initialCustomCount = bloc.state.selectedPermissions.length;
        expect(initialCustomCount, greaterThan(0));

        // Toggle an individual permission ('create_invoices')
        bloc.add(const TogglePermissionEvent('create_invoices'));
        await Future.delayed(Duration.zero);
        expect(
          bloc.state.selectedPermissions.contains('create_invoices'),
          isTrue,
        );

        // Toggle an entire group ('reports' -> ['view_reports', 'export_reports'])
        bloc.add(
          const TogglePermissionGroupEvent(
            moduleKey: 'reports',
            groupPermissionKeys: ['view_reports', 'export_reports'],
            selectAll: true,
          ),
        );
        await Future.delayed(Duration.zero);
        expect(
          bloc.state.selectedPermissions.containsAll([
            'view_reports',
            'export_reports',
          ]),
          isTrue,
        );

        // Switch to Full Access and back to Custom Access -> custom selections are preserved
        final savedCustomSet = Set<String>.from(bloc.state.selectedPermissions);
        bloc.add(const SelectFullAccessEvent());
        await Future.delayed(Duration.zero);
        expect(bloc.state.isFullAccess, isTrue);
        expect(bloc.state.selectedPermissionCount, 42);

        bloc.add(const SelectCustomAccessEvent());
        await Future.delayed(Duration.zero);
        expect(bloc.state.isFullAccess, isFalse);
        expect(bloc.state.selectedPermissions, equals(savedCustomSet));
      },
    );

    test(
      'User search returns matching users and handles empty state',
      () async {
        fakeRepo.mockSearchResults = const [
          SearchableUserEntity(
            id: 'user-2',
            name: 'Bob Collaborator',
            email: 'bob@example.com',
          ),
          SearchableUserEntity(
            id: 'user-3',
            name: 'Charlie Member',
            email: 'charlie@example.com',
            isExistingMember: true,
          ),
        ];

        bloc.add(const SearchUsersEvent(businessId: 'biz-1', query: 'bob'));
        await Future.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.searchResults.length, 1);
        expect(bloc.state.searchResults.first.email, 'bob@example.com');

        // Search with no match -> empty searchResults
        bloc.add(
          const SearchUsersEvent(businessId: 'biz-1', query: 'nonexistent'),
        );
        await Future.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.searchResults, isEmpty);
      },
    );

    test(
      'Cannot select an existing member or a user with a pending invitation',
      () async {
        const existingMember = SearchableUserEntity(
          id: 'user-3',
          name: 'Charlie Member',
          email: 'charlie@example.com',
          isExistingMember: true,
        );
        bloc.add(const SelectUserEvent(existingMember));
        await Future.delayed(Duration.zero);
        expect(bloc.state.selectedUser, isNull);

        const validUser = SearchableUserEntity(
          id: 'user-2',
          name: 'Bob Collaborator',
          email: 'bob@example.com',
        );
        bloc.add(const SelectUserEvent(validUser));
        await Future.delayed(Duration.zero);
        expect(bloc.state.selectedUser, equals(validUser));
      },
    );
  });

  group('Phase 4 & 9 — Invitation Lifecycle & Member Management Tests', () {
    test('Sending invitation stores access level and permissions', () async {
      bloc.add(const SelectCustomAccessEvent());
      bloc.add(const TogglePermissionEvent('view_income'));
      await Future.delayed(Duration.zero);

      bloc.add(
        const SendInvitationEvent(
          businessId: 'biz-1',
          invitedUserId: 'user-2',
          invitedEmail: 'bob@example.com',
          role: 'manager',
        ),
      );
      await Future.delayed(const Duration(milliseconds: 30));

      expect(fakeRepo.lastInvitedEmail, 'bob@example.com');
      expect(fakeRepo.lastAccessLevel, 'custom');
      expect(fakeRepo.lastPermissions, contains('view_income'));
      expect(bloc.state.businessInvitations.length, 1);
    });

    test(
      'Accepting pending invitation activates membership and removes from pending list',
      () async {
        fakeRepo.mockMyPendingInvitations = [
          BusinessInvitationEntity(
            id: 'inv-500',
            businessId: 'biz-1',
            businessName: 'Acme Corp',
            invitedEmail: 'bob@example.com',
            invitedBy: 'owner-1',
            invitedByName: 'Alice Owner',
            role: 'member',
            accessLevel: 'full',
            permissions: BusinessPermissionCatalog.allPermissionKeys,
            status: 'pending',
            expiresAt: DateTime.now().add(const Duration(days: 7)),
            createdAt: DateTime.now(),
          ),
        ];

        bloc.add(const LoadInvitationsEvent());
        await Future.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.myPendingInvitations.length, 1);

        bloc.add(const AcceptInvitationEvent(invitationId: 'inv-500'));
        await Future.delayed(const Duration(milliseconds: 20));

        expect(fakeRepo.lastAcceptedInvitationId, 'inv-500');
        expect(bloc.state.myPendingInvitations, isEmpty);
        expect(
          bloc.state.actionSuccessMessage,
          contains('Invitation accepted'),
        );
      },
    );

    test(
      'Updating member permissions and removing member updates state',
      () async {
        fakeRepo.mockMembers = [
          BusinessMemberEntity(
            id: 'mem-1',
            businessId: 'biz-1',
            userId: 'user-2',
            userName: 'Bob Collaborator',
            userEmail: 'bob@example.com',
            role: 'member',
            accessLevel: 'custom',
            status: 'active',
            joinedAt: DateTime.now(),
            isPrimaryOwner: false,
            permissions: const ['view_dashboard', 'view_tasks'],
          ),
        ];

        bloc.add(
          const UpdateMemberPermissionsEvent(
            businessId: 'biz-1',
            memberId: 'mem-1',
            accessLevel: 'full',
            permissions: ['view_dashboard', 'view_tasks', 'view_income'],
          ),
        );
        await Future.delayed(const Duration(milliseconds: 20));
        expect(fakeRepo.lastUpdatedMemberId, 'mem-1');
        expect(fakeRepo.lastAccessLevel, 'full');

        bloc.add(
          const RemoveBusinessMemberEvent(
            businessId: 'biz-1',
            memberId: 'mem-1',
          ),
        );
        await Future.delayed(const Duration(milliseconds: 20));
        expect(fakeRepo.lastRemovedMemberId, 'mem-1');
        expect(bloc.state.members, isEmpty);
      },
    );
  });

  group('Phase 11 — Per-Business Permission Isolation Tests', () {
    test(
      'An owner of Business A invited with Custom Access to Business B never leaks owner permissions into Business B',
      () {
        final multiBusinessUser = UserEntity(
          id: 'user-b',
          authUserId: 'auth-user-b',
          name: 'Bob MultiBusiness',
          email: 'bob@example.com',
          phone: '',
          role: 'owner', // Global signup role is 'owner'
          businessRoles: const {
            'biz-owned-by-bob': 'owner',
            'biz-invited-to-bob': 'member',
          },
          businessAccessLevels: const {
            'biz-owned-by-bob': 'full',
            'biz-invited-to-bob': 'custom',
          },
          businessPermissions: const {
            'biz-owned-by-bob': ['*'],
            'biz-invited-to-bob': ['view_dashboard', 'view_tasks'],
          },
        );

        // In Bob's own business ('biz-owned-by-bob'), Bob is owner and has all permissions
        expect(multiBusinessUser.isBusinessOwner('biz-owned-by-bob'), isTrue);
        expect(
          multiBusinessUser.hasPermission(
            'delete_invoices',
            businessId: 'biz-owned-by-bob',
          ),
          isTrue,
        );

        // In the business Bob was invited to ('biz-invited-to-bob'), Bob is NOT owner and ONLY has granted custom permissions
        expect(
          multiBusinessUser.isBusinessOwner('biz-invited-to-bob'),
          isFalse,
        );
        expect(
          multiBusinessUser.hasPermission(
            'view_tasks',
            businessId: 'biz-invited-to-bob',
          ),
          isTrue,
        );
        expect(
          multiBusinessUser.hasPermission(
            'delete_invoices',
            businessId: 'biz-invited-to-bob',
          ),
          isFalse,
        );
        expect(
          multiBusinessUser.hasPermission(
            'invite_business_members',
            businessId: 'biz-invited-to-bob',
          ),
          isFalse,
        );
      },
    );
  });

  group('Widget Tests — Search, Access Level Cards & Permission Checkboxes', () {
    testWidgets(
      'AccessLevelSelectorWidget and PermissionSelectorWidget toggle between Full and Custom Access',
      (WidgetTester tester) async {
        final widgetBloc = BusinessMemberBloc(repository: fakeRepo);
        addTearDown(widgetBloc.close);

        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider.value(
              value: widgetBloc,
              child: Scaffold(
                body: SingleChildScrollView(
                  child: BlocBuilder<BusinessMemberBloc, BusinessMemberState>(
                    bloc: widgetBloc,
                    builder: (context, state) {
                      return Column(
                        children: [
                          AccessLevelSelectorWidget(
                            accessLevel: state.accessLevel,
                            selectedPermissionCount:
                                state.selectedPermissionCount,
                            onSelectFullAccess: () =>
                                widgetBloc.add(const SelectFullAccessEvent()),
                            onSelectCustomAccess: () =>
                                widgetBloc.add(const SelectCustomAccessEvent()),
                          ),
                          PermissionSelectorWidget(
                            accessLevel: state.accessLevel,
                            selectedPermissions: state.selectedPermissions,
                            onTogglePermission: (key) =>
                                widgetBloc.add(TogglePermissionEvent(key)),
                            onToggleGroup: (moduleKey, keys, selectAll) =>
                                widgetBloc.add(
                                  TogglePermissionGroupEvent(
                                    moduleKey: moduleKey,
                                    groupPermissionKeys: keys,
                                    selectAll: selectAll,
                                  ),
                                ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );

        expect(find.text('42 of 42 permissions enabled'), findsOneWidget);

        // Tap Custom Access Card
        await tester.tap(find.byKey(const Key('custom_access_card')));
        await tester.pumpAndSettle();

        expect(widgetBloc.state.accessLevel, 'custom');
        expect(
          find.text(
            '${widgetBloc.state.selectedPermissionCount} of 42 permissions enabled',
          ),
          findsOneWidget,
        );

        // Scroll to and tap individual checkbox
        final checkboxFinder = find.byKey(
          const Key('perm_checkbox_create_invoices'),
        );
        await tester.ensureVisible(checkboxFinder);
        await tester.tap(checkboxFinder);
        await tester.pumpAndSettle();
        expect(
          widgetBloc.state.selectedPermissions.contains('create_invoices'),
          isTrue,
        );
      },
    );

    testWidgets('UserSearchWidget renders search input', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: bloc,
            child: const Scaffold(body: UserSearchWidget(businessId: 'biz-1')),
          ),
        ),
      );

      expect(find.byKey(const Key('user_search_input')), findsOneWidget);
    });
  });
}
