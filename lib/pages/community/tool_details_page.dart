import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:my_tool_shed/models/community_member.dart';
import 'package:my_tool_shed/models/tool.dart';
import 'package:my_tool_shed/models/tool_rating.dart';
import 'package:my_tool_shed/services/community_service.dart';
import 'package:my_tool_shed/utils/date_formatter.dart';
import 'package:my_tool_shed/utils/logger.dart';
import 'package:my_tool_shed/widgets/community/borrow_request_dialog.dart';
import 'package:my_tool_shed/widgets/member_avatar.dart';
import 'package:my_tool_shed/widgets/tool_image.dart';

class ToolDetailsPage extends StatefulWidget {
  final Tool tool;
  final String currentUserId;

  const ToolDetailsPage({
    super.key,
    required this.tool,
    required this.currentUserId,
  });

  @override
  State<ToolDetailsPage> createState() => _ToolDetailsPageState();
}

class _ToolDetailsPageState extends State<ToolDetailsPage> {
  late Tool _tool;
  final _communityService = CommunityService();
  late final Stream<List<ToolRating>> _ratingsStream =
      _communityService.getToolRatings(widget.tool.id);

  String get _effectiveUserId => widget.currentUserId.isNotEmpty
      ? widget.currentUserId
      : (FirebaseAuth.instance.currentUser?.uid ?? '');

  @override
  void initState() {
    super.initState();
    _tool = widget.tool;
  }

  void _updateTool(Tool updatedTool) {
    if (!mounted) return;
    setState(() {
      _tool = updatedTool;
    });
  }

  void _showBorrowRequestDialog() {
    final uid = _effectiveUserId;
    if (uid.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (dialogContext) => BorrowRequestDialog(
        tool: _tool,
        onSubmit: (startDate, endDate, notes) async {
          try {
            await FirebaseFirestore.instance.collection('borrow_requests').add({
              'toolId': _tool.id,
              'toolName': _tool.name,
              'borrowerId': uid,
              'borrowerName':
                  FirebaseAuth.instance.currentUser?.displayName ?? l10n.defaultUser,
              'ownerId': _tool.ownerId,
              'requestDate': Timestamp.fromDate(startDate),
              'dueDate': Timestamp.fromDate(endDate),
              'notes': notes.trim().isEmpty ? null : notes.trim(),
              'status': 'pending',
              'createdAt': FieldValue.serverTimestamp(),
            });
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.borrowRequestSubmitted),
                  backgroundColor: Colors.green,
                ),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.failedToSubmitBorrowRequest('$e')),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
      ),
    );
  }

  Future<void> _showAddBorrowerDialog(List<String> allowedBorrowers,
      Function(List<String>) onBorrowersUpdated) async {
    final l10n = AppLocalizations.of(context)!;
    final searchController = TextEditingController();
    String searchQuery = '';

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(l10n.addAllowedBorrowers),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: l10n.searchCommunityMembers,
                        prefixIcon: const Icon(Icons.search),
                      ),
                      onChanged: (value) {
                        setDialogState(() {
                          searchQuery = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 260,
                      child: StreamBuilder<List<CommunityMember>>(
                        stream: _communityService.getCommunityMembers(),
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return Text(
                                l10n.errorLoadingData('${snapshot.error}'));
                          }

                          if (!snapshot.hasData) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }

                          final members = snapshot.data!
                              .where((member) =>
                                  member.id != _tool.ownerId &&
                                  !allowedBorrowers.contains(member.id) &&
                                  (searchQuery.isEmpty ||
                                      member.name
                                          .toLowerCase()
                                          .contains(searchQuery.toLowerCase())))
                              .toList();

                          if (members.isEmpty) {
                            return Center(child: Text(l10n.noMembersFound));
                          }

                          return ListView.builder(
                            itemCount: members.length,
                            itemBuilder: (context, index) {
                              final member = members[index];
                              return ListTile(
                                leading: MemberAvatar(
                                  photoUrl: member.photoUrl,
                                  fallbackInitial: member.initial,
                                ),
                                title: Text(member.name),
                                subtitle: Text(
                                  l10n.ratingValue(
                                      member.rating.toStringAsFixed(1)),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.add),
                                  onPressed: () {
                                    setDialogState(() {
                                      allowedBorrowers.add(member.id);
                                    });
                                    onBorrowersUpdated(
                                        List<String>.from(allowedBorrowers));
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
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(l10n.done),
                ),
              ],
            );
          },
        ),
      );
    } finally {
      searchController.dispose();
    }
  }

  void _showCommunitySharingDialog() {
    final l10n = AppLocalizations.of(context)!;
    bool requiresApproval = _tool.requiresApproval;
    List<String> allowedBorrowers = List<String>.from(_tool.allowedBorrowers);

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(l10n.communitySharingSettings),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.requireApproval),
                  subtitle: Text(l10n.requireApprovalDescription),
                  value: requiresApproval,
                  onChanged: (value) {
                    setDialogState(() {
                      requiresApproval = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.allowedBorrowers,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (allowedBorrowers.isEmpty)
                  Text(l10n.allCommunityMembersCanBorrow)
                else
                  StreamBuilder<List<CommunityMember>>(
                    stream: _communityService.getCommunityMembers(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const CircularProgressIndicator();
                      }

                      final members = snapshot.data!
                          .where(
                              (member) => allowedBorrowers.contains(member.id))
                          .toList();

                      return Column(
                        children: members
                            .map(
                              (member) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: MemberAvatar(
                                  photoUrl: member.photoUrl,
                                  fallbackInitial: member.initial,
                                ),
                                title: Text(member.name),
                                trailing: IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () {
                                    setDialogState(() {
                                      allowedBorrowers.remove(member.id);
                                    });
                                  },
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _showAddBorrowerDialog(
                    allowedBorrowers,
                    (updated) {
                      setDialogState(() {
                        allowedBorrowers = List<String>.from(updated);
                      });
                    },
                  ),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addBorrower),
                ),
              ],
            ),
          ),
          actions: [
            if (_tool.isAvailableForCommunity)
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _showRemoveFromCommunityDialog();
                },
                child: Text(
                  l10n.stopSharing,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  final updatedTool = _tool.copyWith(
                    isAvailableForCommunity: true,
                    requiresApproval: requiresApproval,
                    allowedBorrowers: allowedBorrowers,
                  );

                  await _communityService
                      .updateToolSharingSettings(updatedTool);

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }
                  _updateTool(updatedTool);

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.toolAvailableForCommunity),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e, stackTrace) {
                  AppLogger.error(
                      'Error updating tool sharing settings', e, stackTrace);
                  if (mounted) {
                    String errorMessage = l10n.failedToUpdateSettings;
                    if (e.toString().contains('permission-denied')) {
                      errorMessage = l10n.noPermissionToUpdate;
                    } else if (e.toString().contains('not-found')) {
                      errorMessage = l10n.toolNotFound;
                    } else if (e.toString().contains('unavailable')) {
                      errorMessage = l10n.networkError;
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(errorMessage),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: Text(
                _tool.isAvailableForCommunity ? l10n.save : l10n.makeAvailable,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRemoveFromCommunityDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.removeFromCommunity),
        content: Text(l10n.removeFromCommunityConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              try {
                final updatedTool = _tool.copyWith(
                  isAvailableForCommunity: false,
                  requiresApproval: true,
                  allowedBorrowers: const [],
                );

                await _communityService.updateToolSharingSettings(updatedTool);

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                _updateTool(updatedTool);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.toolRemovedFromSharing),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e, stackTrace) {
                AppLogger.error(
                    'Error removing tool from community sharing', e, stackTrace);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.failedToRemoveFromCommunity),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: Text(
              l10n.remove,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentUid = _effectiveUserId;
    final isOwner = _tool.ownerId == currentUid;
    final isAllowedBorrower = _tool.allowedBorrowers.isEmpty ||
        _tool.allowedBorrowers.contains(currentUid);
    final canRequestBorrow = !isOwner &&
        _tool.isAvailableForCommunity &&
        !_tool.isBorrowed &&
        isAllowedBorrower;

    return Scaffold(
      appBar: AppBar(
        title: Text(_tool.name),
        actions: [
          if (isOwner)
            IconButton(
              icon: Icon(
                _tool.isAvailableForCommunity
                    ? Icons.people
                    : Icons.people_outline,
              ),
              tooltip: l10n.communitySharingSettings,
              onPressed: _showCommunitySharingDialog,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ToolImage(
                imageUrl: _tool.imagePath,
                placeholderIcon: Icons.build,
                placeholderIconSize: 64,
                showPlaceholderBackground: true,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _tool.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (_tool.brand != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _tool.brand!,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        size: 24,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _tool.communityRating.toStringAsFixed(1),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.ratingsCount(_tool.totalCommunityRatings),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.person,
                        size: 24,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.owner,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              _tool.ownerName,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_tool.location != null) ...[
                    _InfoRow(
                      icon: Icons.location_on,
                      title: l10n.location,
                      content: _tool.location!,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_tool.condition != null) ...[
                    _InfoRow(
                      icon: Icons.build,
                      title: l10n.condition,
                      content: _tool.condition!,
                    ),
                    const SizedBox(height: 16),
                  ],
                  _InfoRow(
                    icon: Icons.calendar_today,
                    title: l10n.lastMaintenance,
                    content: DateFormatter.format(_tool.lastMaintenanceDate),
                  ),
                  if (_tool.maintenanceNotes != null) ...[
                    const SizedBox(height: 16),
                    _InfoRow(
                      icon: Icons.note,
                      title: l10n.maintenanceNotes,
                      content: _tool.maintenanceNotes!,
                    ),
                  ],
                  const SizedBox(height: 24),
                  if (_tool.isAvailableForCommunity) ...[
                    Card(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.people,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _tool.isBorrowed
                                      ? l10n.currentlyBorrowedOut
                                      : l10n.availableForCommunity,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _tool.requiresApproval
                                  ? l10n.borrowRequestsRequireApproval
                                  : l10n.openForImmediateBorrowing,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    l10n.ratingsAndReviews,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  StreamBuilder<List<ToolRating>>(
                    stream: _ratingsStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        AppLogger.error(
                            'Error loading tool ratings', snapshot.error);
                        return Text(
                            l10n.errorLoadingData('${snapshot.error}'));
                      }

                      if (!snapshot.hasData) {
                        return const CircularProgressIndicator();
                      }

                      final ratings = snapshot.data!;
                      if (ratings.isEmpty) {
                        return Text(l10n.noRatingsYet);
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: ratings.length,
                        itemBuilder: (context, index) {
                          final rating = ratings[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text(rating.rating.toStringAsFixed(1)),
                              ),
                              title: Text(rating.comment ?? ''),
                              subtitle: Text(
                                l10n.ratedByOn(
                                  rating.raterName,
                                  DateFormatter.format(rating.ratingDate),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: canRequestBorrow
          ? FloatingActionButton.extended(
              onPressed: _showBorrowRequestDialog,
              icon: const Icon(Icons.add),
              label: Text(l10n.requestToBorrow),
            )
          : null,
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
      children: [
        Icon(
          icon,
          size: 24,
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
              Text(
                content,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
