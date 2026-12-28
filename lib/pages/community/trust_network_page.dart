import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:my_tool_shed/models/community_member.dart';
import 'package:my_tool_shed/pages/community/member_profile_page.dart';
import 'package:my_tool_shed/services/community_service.dart';
import 'package:my_tool_shed/widgets/community/member_card.dart';

class TrustNetworkPage extends StatefulWidget {
  const TrustNetworkPage({super.key});

  @override
  State<TrustNetworkPage> createState() => _TrustNetworkPageState();
}

class _TrustNetworkPageState extends State<TrustNetworkPage> {
  final CommunityService _communityService = CommunityService();
  late final String _currentUserId =
      FirebaseAuth.instance.currentUser?.uid ?? '';
  late final Stream<CommunityMember> _currentMemberStream =
      _communityService.getMemberStream(_currentUserId);
  late final Stream<List<CommunityMember>> _allMembersStream =
      _communityService.getCommunityMembers();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: l10n.trustedMembersTab),
              Tab(text: l10n.trustedByTab),
            ],
          ),
          Expanded(
            child: StreamBuilder<CommunityMember>(
              stream: _currentMemberStream,
              builder: (context, currentUserSnapshot) {
                if (currentUserSnapshot.hasError) {
                  return Center(
                    child: Text(
                        l10n.errorLoadingData('${currentUserSnapshot.error}')),
                  );
                }
                if (!currentUserSnapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final currentUser = currentUserSnapshot.data!;

                return StreamBuilder<List<CommunityMember>>(
                  stream: _allMembersStream,
                  builder: (context, membersSnapshot) {
                    if (membersSnapshot.hasError) {
                      return Center(
                        child: Text(
                            l10n.errorLoadingData('${membersSnapshot.error}')),
                      );
                    }
                    if (!membersSnapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final allMembers = membersSnapshot.data!;
                    final trustedMembers = allMembers
                        .where((m) => currentUser.trustedUsers.contains(m.id))
                        .toList();
                    final trustedByMembers = allMembers
                        .where((m) => currentUser.trustedBy.contains(m.id))
                        .toList();

                    return TabBarView(
                      children: [
                        _MemberListView(
                          members: trustedMembers,
                          emptyMessage: l10n.noTrustedMembers,
                          currentUserId: _currentUserId,
                        ),
                        _MemberListView(
                          members: trustedByMembers,
                          emptyMessage: l10n.noMembersTrustYou,
                          currentUserId: _currentUserId,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberListView extends StatelessWidget {
  final List<CommunityMember> members;
  final String emptyMessage;
  final String currentUserId;

  const _MemberListView({
    required this.members,
    required this.emptyMessage,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    if (members.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            emptyMessage,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: members.length,
      itemBuilder: (context, index) {
        final member = members[index];
        return MemberCard(
          member: member,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MemberProfilePage(
                  member: member,
                  currentUserId: currentUserId,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
