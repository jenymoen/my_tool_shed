import 'package:flutter/material.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:my_tool_shed/models/community_member.dart';
import 'package:my_tool_shed/pages/community/member_profile_page.dart';
import 'package:my_tool_shed/services/community_service.dart';
import 'package:my_tool_shed/widgets/member_avatar.dart';

class CommunityMembersPage extends StatefulWidget {
  final String currentUserId;

  const CommunityMembersPage({
    super.key,
    required this.currentUserId,
  });

  @override
  State<CommunityMembersPage> createState() => _CommunityMembersPageState();
}

class _CommunityMembersPageState extends State<CommunityMembersPage> {
  final CommunityService _communityService = CommunityService();
  late final Stream<List<CommunityMember>> _membersStream =
      _communityService.getCommunityMembers();
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showAddTrustedMemberDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final dialogSearchController = TextEditingController();
    String dialogQuery = '';

    try {
      await showDialog(
        context: context,
        builder: (BuildContext dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              return AlertDialog(
                title: Text(l10n.addTrustedMember),
                content: SizedBox(
                  width: 380,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: dialogSearchController,
                        decoration: InputDecoration(
                          hintText: l10n.searchCommunityMembers,
                          prefixIcon: const Icon(Icons.search),
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (val) {
                          setDialogState(() {
                            dialogQuery = val.trim().toLowerCase();
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 260,
                        child: StreamBuilder<List<CommunityMember>>(
                          stream: _membersStream,
                          builder: (context, snapshot) {
                            if (snapshot.hasError) {
                              return Center(
                                child: Text(
                                    l10n.errorLoadingData('${snapshot.error}')),
                              );
                            }
                            if (!snapshot.hasData) {
                              return const Center(
                                  child: CircularProgressIndicator());
                            }

                            final candidates = snapshot.data!.where((m) {
                              if (m.id == widget.currentUserId) return false;
                              if (m.trustedBy.contains(widget.currentUserId)) {
                                return false;
                              }
                              if (dialogQuery.isEmpty) return true;
                              return m.name
                                      .toLowerCase()
                                      .contains(dialogQuery) ||
                                  (m.email ?? '')
                                      .toLowerCase()
                                      .contains(dialogQuery);
                            }).toList();

                            if (candidates.isEmpty) {
                              return Center(child: Text(l10n.noMembersFound));
                            }

                            return ListView.builder(
                              itemCount: candidates.length,
                              itemBuilder: (context, index) {
                                final candidate = candidates[index];
                                return ListTile(
                                  leading: MemberAvatar(
                                    photoUrl: candidate.photoUrl,
                                    fallbackInitial: candidate.initial,
                                  ),
                                  title: Text(candidate.name),
                                  subtitle: Text(candidate.email ?? ''),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.person_add_alt_1),
                                    tooltip: l10n.addTrustedMember,
                                    onPressed: () async {
                                      try {
                                        await _communityService.addTrust(
                                          widget.currentUserId,
                                          candidate.id,
                                        );
                                        if (mounted) {
                                          ScaffoldMessenger.of(this.context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                l10n.memberAddedToTrust(
                                                    candidate.name),
                                              ),
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        if (mounted) {
                                          ScaffoldMessenger.of(this.context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  l10n.errorUpdatingTrust('$e')),
                                            ),
                                          );
                                        }
                                      }
                                    },
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: Text(l10n.done),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      dialogSearchController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Stack(
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n.searchMembers,
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
            ),
            Expanded(
              child: StreamBuilder<List<CommunityMember>>(
                stream: _membersStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(l10n.errorLoadingData('${snapshot.error}')),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final members = snapshot.data!;
                  final filteredMembers = _searchQuery.isEmpty
                      ? members
                      : members
                          .where((member) =>
                              member.name
                                  .toLowerCase()
                                  .contains(_searchQuery.toLowerCase()) ||
                              (member.email ?? '')
                                  .toLowerCase()
                                  .contains(_searchQuery.toLowerCase()))
                          .toList();

                  if (filteredMembers.isEmpty) {
                    return Center(
                      child: Text(
                        _searchQuery.isEmpty
                            ? l10n.noMembersFound
                            : l10n.noMembersMatchSearch,
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: filteredMembers.length,
                    itemBuilder: (context, index) {
                      final member = filteredMembers[index];
                      return _buildMemberCard(member, l10n);
                    },
                  );
                },
              ),
            ),
          ],
        ),
        if (widget.currentUserId.isNotEmpty)
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton(
              heroTag: 'add_trusted_member_fab',
              onPressed: () => _showAddTrustedMemberDialog(context),
              tooltip: l10n.addTrustedMember,
              child: const Icon(Icons.person_add),
            ),
          ),
      ],
    );
  }

  Widget _buildMemberCard(CommunityMember member, AppLocalizations l10n) {
    final isCurrentUser = member.id == widget.currentUserId;
    final isTrusted = member.trustedBy.contains(widget.currentUserId);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: MemberAvatar(
          photoUrl: member.photoUrl,
          fallbackInitial: member.initial,
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                member.name,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isTrusted) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.verified,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ],
        ),
        subtitle: Text(member.email ?? l10n.noEmailProvided),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isCurrentUser)
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _showEditOwnProfileDialog(context, member),
                tooltip: l10n.editMyProfile,
              ),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MemberProfilePage(
                member: member,
                currentUserId: widget.currentUserId,
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showEditOwnProfileDialog(
      BuildContext context, CommunityMember member) async {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: member.name);
    final emailController = TextEditingController(text: member.email ?? '');
    final phoneController = TextEditingController(text: member.phone ?? '');
    final addressController = TextEditingController(text: member.address ?? '');
    final bioController = TextEditingController(text: member.bio ?? '');
    bool isSaving = false;

    try {
      await showDialog(
        context: context,
        builder: (BuildContext dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              return AlertDialog(
                title: Text(l10n.editProfile),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: InputDecoration(labelText: l10n.name),
                        autofocus: true,
                      ),
                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(labelText: l10n.email),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      TextField(
                        controller: phoneController,
                        decoration: InputDecoration(labelText: l10n.phone),
                        keyboardType: TextInputType.phone,
                      ),
                      TextField(
                        controller: addressController,
                        decoration: InputDecoration(labelText: l10n.address),
                      ),
                      TextField(
                        controller: bioController,
                        decoration: InputDecoration(labelText: l10n.bio),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed:
                        isSaving ? null : () => Navigator.pop(dialogContext),
                    child: Text(l10n.cancel),
                  ),
                  ElevatedButton(
                    onPressed: isSaving
                        ? null
                        : () async {
                            final name = nameController.text.trim();
                            if (name.isEmpty) {
                              ScaffoldMessenger.of(dialogContext).showSnackBar(
                                SnackBar(content: Text(l10n.nameRequired)),
                              );
                              return;
                            }

                            setDialogState(() => isSaving = true);

                            try {
                              final updatedMember = member.copyWith(
                                name: name,
                                email: emailController.text.trim().isEmpty
                                    ? null
                                    : emailController.text.trim(),
                                phone: phoneController.text.trim().isEmpty
                                    ? null
                                    : phoneController.text.trim(),
                                address: addressController.text.trim().isEmpty
                                    ? null
                                    : addressController.text.trim(),
                                bio: bioController.text.trim().isEmpty
                                    ? null
                                    : bioController.text.trim(),
                              );

                              await _communityService
                                  .updateCommunityMember(updatedMember);

                              if (dialogContext.mounted) {
                                Navigator.pop(dialogContext);
                              }
                              if (mounted) {
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.profileUpdatedSuccess),
                                  ),
                                );
                              }
                            } catch (e) {
                              if (dialogContext.mounted) {
                                setDialogState(() => isSaving = false);
                              }
                              if (mounted) {
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text(l10n.errorUpdatingProfile('$e')),
                                  ),
                                );
                              }
                            }
                          },
                    child: isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.save),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
      emailController.dispose();
      phoneController.dispose();
      addressController.dispose();
      bioController.dispose();
    }
  }
}
