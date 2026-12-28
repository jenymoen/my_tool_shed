import 'package:flutter/material.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:my_tool_shed/models/community_member.dart';
import 'package:my_tool_shed/models/tool.dart';
import 'package:my_tool_shed/pages/community/tool_details_page.dart';
import 'package:my_tool_shed/services/community_service.dart';
import 'package:my_tool_shed/widgets/community/tool_card.dart';
import 'package:my_tool_shed/widgets/member_avatar.dart';

class MemberProfilePage extends StatefulWidget {
  final CommunityMember member;
  final String currentUserId;

  const MemberProfilePage({
    super.key,
    required this.member,
    required this.currentUserId,
  });

  @override
  State<MemberProfilePage> createState() => _MemberProfilePageState();
}

class _MemberProfilePageState extends State<MemberProfilePage> {
  final CommunityService _communityService = CommunityService();
  late final Stream<CommunityMember> _memberStream =
      _communityService.getMemberStream(widget.member.id);
  late final Stream<List<Tool>> _memberToolsStream =
      _communityService.getMemberCommunityTools(widget.member.id);
  ScaffoldMessengerState? _scaffoldMessenger;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scaffoldMessenger = ScaffoldMessenger.of(context);
  }

  Future<void> _showEditMemberDialog(
      BuildContext context, CommunityMember currentMember) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;

    final nameController = TextEditingController(text: currentMember.name);
    final emailController =
        TextEditingController(text: currentMember.email ?? '');
    final phoneController =
        TextEditingController(text: currentMember.phone ?? '');
    final addressController =
        TextEditingController(text: currentMember.address ?? '');
    final bioController = TextEditingController(text: currentMember.bio ?? '');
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
                        decoration: InputDecoration(
                          labelText: l10n.name,
                          hintText: l10n.enterYourName,
                        ),
                        autofocus: true,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(
                          labelText: l10n.email,
                          hintText: l10n.enterYourEmail,
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: phoneController,
                        decoration: InputDecoration(
                          labelText: l10n.phone,
                          hintText: l10n.enterYourPhone,
                        ),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: addressController,
                        decoration: InputDecoration(
                          labelText: l10n.address,
                          hintText: l10n.enterYourAddress,
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: bioController,
                        decoration: InputDecoration(
                          labelText: l10n.bio,
                          hintText: l10n.tellUsAboutYourself,
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isSaving
                        ? null
                        : () => Navigator.of(dialogContext).pop(),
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
                              final updatedMember = currentMember.copyWith(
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
                                Navigator.of(dialogContext).pop();
                              }
                              _showSnackBar(l10n.profileUpdatedSuccess);
                            } catch (e) {
                              if (dialogContext.mounted) {
                                setDialogState(() => isSaving = false);
                              }
                              _showSnackBar(l10n.errorUpdatingProfile('$e'));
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

  void _showSnackBar(String message) {
    if (mounted && _scaffoldMessenger != null) {
      _scaffoldMessenger!.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isCurrentUser = widget.member.id == widget.currentUserId;

    return StreamBuilder<CommunityMember>(
      stream: _memberStream,
      initialData: widget.member,
      builder: (context, memberSnapshot) {
        final member = memberSnapshot.data ?? widget.member;
        final isTrusted = member.trustedBy.contains(widget.currentUserId);

        return Scaffold(
          appBar: AppBar(
            title: Text(member.name),
            actions: [
              if (isCurrentUser)
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: l10n.editProfile,
                  onPressed: () => _showEditMemberDialog(context, member),
                ),
              if (!isCurrentUser && widget.currentUserId.isNotEmpty)
                IconButton(
                  icon: Icon(
                    isTrusted ? Icons.verified : Icons.verified_outlined,
                    color: Colors.white,
                    size: isTrusted ? 28 : 24,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor:
                        isTrusted ? Colors.white.withAlpha(51) : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () async {
                    try {
                      if (isTrusted) {
                        await _communityService.removeTrust(
                            widget.currentUserId, member.id);
                        _showSnackBar(l10n.memberRemovedFromTrust);
                      } else {
                        await _communityService.addTrust(
                            widget.currentUserId, member.id);
                        _showSnackBar(l10n.memberAddedToTrust(member.name));
                      }
                    } catch (e) {
                      _showSnackBar(l10n.errorUpdatingTrust('$e'));
                    }
                  },
                  tooltip: isTrusted
                      ? l10n.removeFromTrustNetwork
                      : l10n.addToTrustNetwork,
                ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    MemberAvatar(
                      photoUrl: member.photoUrl,
                      fallbackInitial: member.initial,
                      radius: 40,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.name,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          if (member.email != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              member.email!,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (member.address != null) ...[
                  _InfoRow(
                    icon: Icons.location_on,
                    title: l10n.address,
                    content: member.address!,
                  ),
                  const SizedBox(height: 16),
                ],
                if (member.phone != null) ...[
                  _InfoRow(
                    icon: Icons.phone,
                    title: l10n.phone,
                    content: member.phone!,
                  ),
                  const SizedBox(height: 16),
                ],
                if (member.bio != null) ...[
                  _InfoRow(
                    icon: Icons.info,
                    title: l10n.about,
                    content: member.bio!,
                  ),
                  const SizedBox(height: 16),
                ],
                _InfoRow(
                  icon: Icons.people,
                  title: l10n.trustNetwork,
                  content: l10n.trustNetworkSummary(
                    member.trustedBy.length,
                    member.trustedUsers.length,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.availableTools,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                StreamBuilder<List<Tool>>(
                  stream: _memberToolsStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text(l10n.errorLoadingTools('${snapshot.error}'));
                    }

                    if (!snapshot.hasData) {
                      return const CircularProgressIndicator();
                    }

                    final tools = snapshot.data!;
                    if (tools.isEmpty) {
                      return Text(l10n.noToolsAvailableForBorrowing);
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: tools.length,
                      itemBuilder: (context, index) {
                        final tool = tools[index];
                        return ToolCard(
                          tool: tool,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ToolDetailsPage(
                                  tool: tool,
                                  currentUserId: widget.currentUserId,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.secondary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                content,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
