import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:my_tool_shed/models/borrow_request.dart';
import 'package:my_tool_shed/models/tool.dart';
import 'package:my_tool_shed/services/community_service.dart';
import 'package:my_tool_shed/services/notification_service.dart';
import 'package:my_tool_shed/utils/date_formatter.dart';

class BorrowRequestsPage extends StatefulWidget {
  const BorrowRequestsPage({super.key});

  @override
  State<BorrowRequestsPage> createState() => _BorrowRequestsPageState();
}

class _BorrowRequestsPageState extends State<BorrowRequestsPage> {
  final CommunityService _communityService = CommunityService();
  late final String _currentUserId =
      FirebaseAuth.instance.currentUser?.uid ?? '';
  late final Stream<List<BorrowRequest>> _incomingStream =
      _communityService.getIncomingBorrowRequests(_currentUserId);
  late final Stream<List<BorrowRequest>> _outgoingStream =
      _communityService.getOutgoingBorrowRequests(_currentUserId);

  Future<void> _respond(BorrowRequest request, bool approve) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await _communityService.respondToBorrowRequest(
        request,
        approve: approve,
      );
      if (approve) {
        await NotificationService().scheduleReturnReminder(
          Tool(
            id: request.toolId,
            name: request.toolName,
            ownerId: request.ownerId,
            ownerName: '',
            isBorrowed: true,
            returnDate: request.dueDate,
          ),
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve ? l10n.requestApprovedSuccess : l10n.requestDeclinedSuccess,
          ),
          backgroundColor: approve ? Colors.green : null,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.errorLoadingData('$e')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildStatusChip(BorrowRequest req, AppLocalizations l10n) {
    final (label, color) = switch (req.status) {
      'approved' => (l10n.statusApproved, Colors.green),
      'declined' => (l10n.statusDeclined, Colors.red),
      _ => (l10n.statusPending, Colors.orange.shade800),
    };
    return Chip(
      label: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      side: BorderSide(color: color),
      visualDensity: VisualDensity.compact,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: l10n.incomingRequests),
              Tab(text: l10n.outgoingRequests),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                StreamBuilder<List<BorrowRequest>>(
                  stream: _incomingStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(l10n.errorLoadingData('${snapshot.error}')),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final requests = snapshot.data!;
                    if (requests.isEmpty) {
                      return Center(child: Text(l10n.noIncomingRequests));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final req = requests[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        req.toolName,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    _buildStatusChip(req, l10n),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(l10n.requestedBy(req.borrowerName)),
                                Text(
                                  l10n.requestDates(
                                    DateFormatter.format(req.requestDate),
                                    DateFormatter.format(req.dueDate),
                                  ),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                if (req.notes != null &&
                                    req.notes!.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    req.notes!,
                                    style: const TextStyle(
                                        fontStyle: FontStyle.italic),
                                  ),
                                ],
                                if (req.isPending) ...[
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      OutlinedButton(
                                        onPressed: () => _respond(req, false),
                                        child: Text(l10n.decline),
                                      ),
                                      const SizedBox(width: 8),
                                      FilledButton.icon(
                                        onPressed: () => _respond(req, true),
                                        icon: const Icon(Icons.check, size: 18),
                                        label: Text(l10n.approve),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
                StreamBuilder<List<BorrowRequest>>(
                  stream: _outgoingStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(l10n.errorLoadingData('${snapshot.error}')),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final requests = snapshot.data!;
                    if (requests.isEmpty) {
                      return Center(child: Text(l10n.noOutgoingRequests));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final req = requests[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            title: Text(
                              req.toolName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.requestDates(
                                    DateFormatter.format(req.requestDate),
                                    DateFormatter.format(req.dueDate),
                                  ),
                                ),
                                if (req.notes != null && req.notes!.isNotEmpty)
                                  Text(
                                    req.notes!,
                                    style: const TextStyle(
                                        fontStyle: FontStyle.italic),
                                  ),
                              ],
                            ),
                            trailing: _buildStatusChip(req, l10n),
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
    );
  }
}
