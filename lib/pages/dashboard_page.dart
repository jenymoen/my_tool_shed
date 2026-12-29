import 'package:flutter/material.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:my_tool_shed/models/community_member.dart';
import 'package:my_tool_shed/models/tool.dart';
import 'package:my_tool_shed/services/community_service.dart';
import 'package:my_tool_shed/services/firestore_service.dart';
import 'package:my_tool_shed/services/notification_service.dart';
import 'package:my_tool_shed/utils/ad_constants.dart';
import 'package:my_tool_shed/utils/date_formatter.dart';
import 'package:my_tool_shed/utils/logger.dart';
import 'package:my_tool_shed/widgets/ad_banner_widget.dart';
import 'package:my_tool_shed/widgets/app_drawer.dart';
import 'package:my_tool_shed/widgets/app_navigation_scope.dart';
import 'package:my_tool_shed/widgets/tool_image.dart';
import 'package:url_launcher/url_launcher.dart';

class DashboardPage extends StatefulWidget {
  final Function(Locale) onLocaleChanged;

  const DashboardPage({
    super.key,
    required this.onLocaleChanged,
  });

  @override
  State<DashboardPage> createState() => DashboardPageState();
}

class DashboardPageState extends State<DashboardPage> {
  final FirestoreService _firestoreService = FirestoreService();
  late final Stream<List<Tool>> _toolsStream =
      _firestoreService.getToolsStream();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Tool> _filterBorrowedTools(List<Tool> allTools) {
    if (allTools.isEmpty) return [];
    return allTools.where((tool) => tool.isBorrowed).toList();
  }

  List<Tool> _getDueSoonTools(List<Tool> borrowedTools) {
    if (borrowedTools.isEmpty) return [];
    return borrowedTools.where((tool) {
      if (tool.returnDate != null) {
        final daysUntilDue = DateFormatter.daysUntilDue(tool.returnDate!);
        return daysUntilDue <= 7 && daysUntilDue >= 0;
      }
      return false;
    }).toList()
      ..sort((a, b) => a.returnDate!.compareTo(b.returnDate!));
  }

  List<Tool> _getOverdueTools(List<Tool> borrowedTools) {
    if (borrowedTools.isEmpty) return [];
    return borrowedTools.where((tool) {
      if (tool.returnDate != null) {
        return DateFormatter.daysUntilDue(tool.returnDate!) < 0;
      }
      return false;
    }).toList()
      ..sort((a, b) => a.returnDate!.compareTo(b.returnDate!));
  }

  List<Tool> _getRegularBorrowedTools(List<Tool> borrowedTools) {
    if (borrowedTools.isEmpty) return [];
    final dueSoonIds = _getDueSoonTools(borrowedTools).map((t) => t.id).toSet();
    final overdueIds = _getOverdueTools(borrowedTools).map((t) => t.id).toSet();
    return borrowedTools
        .where((tool) =>
            !dueSoonIds.contains(tool.id) && !overdueIds.contains(tool.id))
        .toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  (String, Color) _getToolStatus(Tool tool, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!tool.isBorrowed) {
      return (l10n.available, Colors.green);
    }

    if (tool.returnDate != null) {
      final daysUntilDue = DateFormatter.daysUntilDue(tool.returnDate!);
      if (daysUntilDue < 0) {
        return (
          l10n.overdueBy(l10n.days(-daysUntilDue)),
          Colors.red,
        );
      } else if (daysUntilDue <= 7) {
        return (
          l10n.dueIn(l10n.days(daysUntilDue)),
          Colors.orange,
        );
      } else {
        return (
          l10n.dueIn(l10n.days(daysUntilDue)),
          Theme.of(context).colorScheme.secondary,
        );
      }
    }
    return (l10n.borrowed, Colors.green);
  }

  Future<void> _launchContactUri(Uri uri) async {
    try {
      await launchUrl(uri);
    } catch (e) {
      AppLogger.warning('Could not launch contact URI $uri: $e');
    }
  }

  Widget _buildSummaryBar({
    required int totalCount,
    required int borrowedCount,
    required int dueSoonCount,
    required int overdueCount,
    required AppLocalizations l10n,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Row(
        children: [
          _SummaryStatCard(
            label: l10n.totalToolsCount,
            count: totalCount,
            color: Theme.of(context).colorScheme.primary,
            icon: Icons.handyman_outlined,
          ),
          const SizedBox(width: 8),
          _SummaryStatCard(
            label: l10n.borrowedCountLabel,
            count: borrowedCount,
            color: Colors.blueGrey,
            icon: Icons.outbox_outlined,
          ),
          const SizedBox(width: 8),
          _SummaryStatCard(
            label: l10n.dueSoonCountLabel,
            count: dueSoonCount,
            color: Colors.orange.shade700,
            icon: Icons.schedule,
          ),
          const SizedBox(width: 8),
          _SummaryStatCard(
            label: l10n.overdueCountLabel,
            count: overdueCount,
            color: Colors.red.shade700,
            icon: Icons.warning_amber_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildAttentionBanner(int urgentCount, AppLocalizations l10n) {
    if (urgentCount <= 0) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Card(
        color: scheme.errorContainer,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                Icons.notifications_active_outlined,
                color: scheme.onErrorContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.overdueBannerMessage(urgentCount),
                  style: TextStyle(
                    color: scheme.onErrorContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdWidget() {
    return AdBannerWidget(
      adUnitId: AdConstants.getAdUnitId(
        AdConstants.dashboardBannerAdUnitId,
      ),
    );
  }

  Widget _buildToolThumbnail(String? imagePath) {
    return ToolImage(
      imageUrl: imagePath,
      width: 52,
      height: 52,
      borderRadius: BorderRadius.circular(8.0),
      placeholderIconSize: 38,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(l10n.dashboard),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
      ),
      drawer: AppDrawer(onLocaleChanged: widget.onLocaleChanged),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Tool>>(
              stream: _toolsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(l10n.errorLoadingTools('${snapshot.error}')),
                  );
                }

                final allTools = snapshot.data ?? const <Tool>[];
                if (allTools.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.handyman_outlined,
                            size: 64,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.noToolsYet,
                            style: Theme.of(context).textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () {
                              AppNavigationScope.maybeOf(context)
                                  ?.onSelectSection(AppSection.tools);
                            },
                            icon: const Icon(Icons.add),
                            label: Text(l10n.addNewTool),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final borrowedTools = _filterBorrowedTools(allTools);
                final overdueTools = _getOverdueTools(borrowedTools);
                final dueSoonTools = _getDueSoonTools(borrowedTools);
                final regularBorrowedTools =
                    _getRegularBorrowedTools(borrowedTools);

                final urgentCount = borrowedTools.where((t) {
                  if (t.returnDate == null) return false;
                  return DateFormatter.daysUntilDue(t.returnDate!) <= 3;
                }).length;

                if (borrowedTools.isEmpty) {
                  return Column(
                    children: [
                      _buildSummaryBar(
                        totalCount: allTools.length,
                        borrowedCount: 0,
                        dueSoonCount: 0,
                        overdueCount: 0,
                        l10n: l10n,
                      ),
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  size: 68,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  l10n.allToolsInShedTitle,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.allToolsInShedSubtitle,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                final List<Widget> listItems = [
                  _buildSummaryBar(
                    totalCount: allTools.length,
                    borrowedCount: borrowedTools.length,
                    dueSoonCount: dueSoonTools.length,
                    overdueCount: overdueTools.length,
                    l10n: l10n,
                  ),
                  _buildAttentionBanner(urgentCount, l10n),
                ];

                if (overdueTools.isNotEmpty) {
                  listItems.add(Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                    child: Text(
                      '${l10n.overdue} (${overdueTools.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ));
                  listItems.addAll(overdueTools.map(_buildToolTile));
                  listItems.add(const Divider());
                }

                if (dueSoonTools.isNotEmpty) {
                  listItems.add(Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                    child: Text(
                      '${l10n.dueSoon} (${dueSoonTools.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.orange.shade800,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ));
                  listItems.addAll(dueSoonTools.map(_buildToolTile));
                  listItems.add(const Divider());
                }

                if (regularBorrowedTools.isNotEmpty) {
                  listItems.add(Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                    child: Text(
                      '${l10n.otherBorrowedItems} (${regularBorrowedTools.length})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ));
                  listItems.addAll(regularBorrowedTools.map(_buildToolTile));
                }

                return ListView(
                  padding: const EdgeInsets.only(bottom: 88),
                  children: listItems,
                );
              },
            ),
          ),
          _buildAdWidget(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'borrow_tool_dashboard',
        onPressed: () => _showSelectToolToBorrowDialog(context),
        tooltip: l10n.borrowTool,
        icon: const Icon(Icons.outbox_outlined),
        label: Text(l10n.borrowTool),
      ),
    );
  }

  Widget _buildToolTile(Tool tool) {
    final l10n = AppLocalizations.of(context)!;
    final (statusText, statusColor) = _getToolStatus(tool, context);
    final hasPhone =
        tool.borrowerPhone != null && tool.borrowerPhone!.trim().isNotEmpty;
    final hasEmail =
        tool.borrowerEmail != null && tool.borrowerEmail!.trim().isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      child: ListTile(
        leading: _buildToolThumbnail(tool.imagePath),
        title: Text(
          tool.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              statusText,
              style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
            ),
            if (tool.brand != null && tool.brand!.isNotEmpty)
              Text(l10n.brand(tool.brand!)),
            Text(l10n.borrowedBy(tool.borrowedBy ?? 'N/A')),
            if (tool.returnDate != null)
              Text(l10n.returnBy(DateFormatter.format(tool.returnDate!))),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasPhone) ...[
              IconButton(
                icon: const Icon(Icons.phone_outlined, size: 20),
                tooltip: l10n.callBorrower,
                onPressed: () => _launchContactUri(
                  Uri(scheme: 'tel', path: tool.borrowerPhone!.trim()),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.sms_outlined, size: 20),
                tooltip: l10n.smsBorrower,
                onPressed: () => _launchContactUri(
                  Uri(scheme: 'sms', path: tool.borrowerPhone!.trim()),
                ),
              ),
            ],
            if (hasEmail)
              IconButton(
                icon: const Icon(Icons.email_outlined, size: 20),
                tooltip: l10n.emailBorrower,
                onPressed: () => _launchContactUri(
                  Uri(
                    scheme: 'mailto',
                    path: tool.borrowerEmail!.trim(),
                    queryParameters: {'subject': tool.name},
                  ),
                ),
              ),
            IconButton(
              icon: const Icon(Icons.undo),
              tooltip: l10n.returnTool,
              onPressed: () => _showReturnToolDialog(tool),
            ),
          ],
        ),
        onTap: () => _showReturnToolDialog(tool),
      ),
    );
  }

  Future<void> _showSelectToolToBorrowDialog(BuildContext pageContext) async {
    final l10n = AppLocalizations.of(context)!;
    final currentUser = _firestoreService.currentUser;
    final communityService = CommunityService();
    final notificationService = NotificationService();

    List<Tool> availableTools = [];
    List<CommunityMember> communityMembers = [];

    try {
      final allTools = await _firestoreService.getToolsStream().first;
      availableTools = allTools.where((tool) => !tool.isBorrowed).toList();
      final allMembers = await communityService.getCommunityMembers().first;
      communityMembers =
          allMembers.where((m) => m.id != currentUser?.uid).toList();
    } catch (e) {
      if (!pageContext.mounted) return;
      ScaffoldMessenger.of(pageContext).showSnackBar(
        SnackBar(content: Text(l10n.errorLoadingData('$e'))),
      );
      return;
    }

    if (!pageContext.mounted) return;

    if (availableTools.isEmpty) {
      await showDialog(
        context: pageContext,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: Text(l10n.borrowTool),
            content: Text(l10n.allToolsBorrowedOrEmpty),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.ok),
              ),
            ],
          );
        },
      );
      return;
    }

    final manualNameController = TextEditingController();
    final manualPhoneController = TextEditingController();
    final manualEmailController = TextEditingController();

    Tool? selectedTool;
    CommunityMember? selectedBorrower;
    bool useManualBorrower = communityMembers.isEmpty;
    final now = DateTime.now();
    DateTime? startDate = DateTime(now.year, now.month, now.day);
    DateTime? returnDate;
    bool isSubmitting = false;

    try {
      await showDialog(
        context: pageContext,
        builder: (BuildContext dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              Future<void> selectDate(bool isStartDate) async {
                final today = DateTime.now();
                final todayDate = DateTime(today.year, today.month, today.day);
                final minDate =
                    isStartDate ? todayDate : (startDate ?? todayDate);
                final currentSelected = isStartDate ? startDate : returnDate;
                final initial = (currentSelected != null &&
                        !currentSelected.isBefore(minDate))
                    ? currentSelected
                    : minDate;

                final DateTime? picked = await showDatePicker(
                  context: dialogContext,
                  initialDate: initial,
                  firstDate: minDate,
                  lastDate: todayDate.add(const Duration(days: 365)),
                );
                if (picked != null) {
                  setDialogState(() {
                    if (isStartDate) {
                      startDate = picked;
                      if (returnDate != null &&
                          returnDate!.isBefore(startDate!)) {
                        returnDate = null;
                      }
                    } else {
                      returnDate = picked;
                    }
                  });
                }
              }

              final hasValidBorrower = useManualBorrower
                  ? manualNameController.text.trim().isNotEmpty
                  : selectedBorrower != null;
              final canSubmit = !isSubmitting &&
                  selectedTool != null &&
                  startDate != null &&
                  returnDate != null &&
                  hasValidBorrower;

              return AlertDialog(
                title: Text(l10n.borrowTool),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<Tool>(
                        initialValue: selectedTool,
                        onChanged: (Tool? newValue) {
                          setDialogState(() {
                            selectedTool = newValue;
                          });
                        },
                        items: availableTools
                            .map<DropdownMenuItem<Tool>>((Tool tool) {
                          return DropdownMenuItem<Tool>(
                            value: tool,
                            child: Text(tool.name),
                          );
                        }).toList(),
                        decoration: InputDecoration(
                          labelText: l10n.selectToolToBorrow,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.startDate,
                                  style: Theme.of(dialogContext)
                                      .textTheme
                                      .titleSmall,
                                ),
                                const SizedBox(height: 4),
                                OutlinedButton(
                                  onPressed: () => selectDate(true),
                                  child: Text(
                                    startDate == null
                                        ? l10n.selectStartDate
                                        : DateFormatter.format(startDate!),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.returnDate,
                                  style: Theme.of(dialogContext)
                                      .textTheme
                                      .titleSmall,
                                ),
                                const SizedBox(height: 4),
                                OutlinedButton(
                                  onPressed: startDate == null
                                      ? null
                                      : () => selectDate(false),
                                  child: Text(
                                    returnDate == null
                                        ? l10n.selectReturnDate
                                        : DateFormatter.format(returnDate!),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (communityMembers.isNotEmpty)
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.enterBorrowerManually),
                          value: useManualBorrower,
                          onChanged: (val) {
                            setDialogState(() {
                              useManualBorrower = val;
                            });
                          },
                        ),
                      if (!useManualBorrower && communityMembers.isNotEmpty)
                        DropdownButtonFormField<CommunityMember>(
                          initialValue: selectedBorrower,
                          hint: Text(l10n.chooseCommunityMember),
                          onChanged: (CommunityMember? newValue) {
                            setDialogState(() {
                              selectedBorrower = newValue;
                            });
                          },
                          items: communityMembers
                              .map<DropdownMenuItem<CommunityMember>>(
                                  (CommunityMember member) {
                            return DropdownMenuItem<CommunityMember>(
                              value: member,
                              child: Text(member.name),
                            );
                          }).toList(),
                          decoration: InputDecoration(
                            labelText: l10n.borrowerName,
                            border: const OutlineInputBorder(),
                          ),
                        )
                      else ...[
                        TextField(
                          controller: manualNameController,
                          decoration: InputDecoration(
                            labelText: l10n.borrowerName,
                            hintText: l10n.enterBorrowerName,
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (_) => setDialogState(() {}),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: manualPhoneController,
                          decoration: InputDecoration(
                            labelText: l10n.phoneNumber,
                            hintText: l10n.enterBorrowerPhone,
                            border: const OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: manualEmailController,
                          decoration: InputDecoration(
                            labelText: l10n.email,
                            hintText: l10n.enterBorrowerEmail,
                            border: const OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ],
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isSubmitting
                        ? null
                        : () => Navigator.of(dialogContext).pop(),
                    child: Text(l10n.cancel),
                  ),
                  ElevatedButton(
                    onPressed: canSubmit
                        ? () async {
                            setDialogState(() {
                              isSubmitting = true;
                            });
                            try {
                              final borrowerName = useManualBorrower
                                  ? manualNameController.text.trim()
                                  : selectedBorrower!.name;
                              final borrowerId = useManualBorrower
                                  ? null
                                  : selectedBorrower!.id;
                              final borrowerPhone = useManualBorrower
                                  ? (manualPhoneController.text.trim().isEmpty
                                      ? null
                                      : manualPhoneController.text.trim())
                                  : selectedBorrower!.phone;
                              final borrowerEmail = useManualBorrower
                                  ? (manualEmailController.text.trim().isEmpty
                                      ? null
                                      : manualEmailController.text.trim())
                                  : selectedBorrower!.email;

                              final updatedTool = selectedTool!.copyWith(
                                isBorrowed: true,
                                borrowedBy: borrowerName,
                                borrowedById: borrowerId,
                                borrowDate: startDate,
                                returnDate: returnDate,
                                borrowerPhone: borrowerPhone,
                                borrowerEmail: borrowerEmail,
                              );
                              await _firestoreService.updateTool(updatedTool);
                              await notificationService
                                  .scheduleReturnReminder(updatedTool);

                              AppLogger.info(
                                  'Tool borrowed: ${selectedTool!.name} by $borrowerName');

                              if (dialogContext.mounted) {
                                Navigator.of(dialogContext).pop();
                              }
                              if (pageContext.mounted) {
                                ScaffoldMessenger.of(pageContext).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      l10n.toolLentSuccess(
                                          selectedTool!.name, borrowerName),
                                    ),
                                  ),
                                );
                              }
                            } catch (e) {
                              if (dialogContext.mounted) {
                                setDialogState(() {
                                  isSubmitting = false;
                                });
                              }
                              if (pageContext.mounted) {
                                ScaffoldMessenger.of(pageContext).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text(l10n.errorBorrowingTool('$e')),
                                  ),
                                );
                              }
                            }
                          }
                        : null,
                    child: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.markAsBorrowed),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      manualNameController.dispose();
      manualPhoneController.dispose();
      manualEmailController.dispose();
    }
  }

  Future<void> _showReturnToolDialog(Tool tool) async {
    final l10n = AppLocalizations.of(context)!;
    final notificationService = NotificationService();
    final notesController = TextEditingController();
    bool isProcessing = false;

    try {
      await showDialog(
        context: context,
        builder: (BuildContext dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              return AlertDialog(
                title: Text(l10n.returnTool),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tool.name,
                                style: Theme.of(dialogContext)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              if (tool.brand != null && tool.brand!.isNotEmpty)
                                Text(l10n.brand(tool.brand!)),
                              Text(l10n.borrowedBy(tool.borrowedBy ?? 'N/A')),
                              if (tool.returnDate != null)
                                Text(
                                    '${l10n.returnDate}: ${DateFormatter.format(tool.returnDate!)}'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: notesController,
                        decoration: InputDecoration(
                          labelText: l10n.returnNotes,
                          hintText: l10n.addReturnNotes,
                          border: const OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isProcessing
                        ? null
                        : () => Navigator.of(dialogContext).pop(),
                    child: Text(l10n.cancel),
                  ),
                  ElevatedButton(
                    onPressed: isProcessing
                        ? null
                        : () async {
                            setDialogState(() {
                              isProcessing = true;
                            });

                            try {
                              final now = DateTime.now();
                              final historyEntry = BorrowHistory(
                                id: now.millisecondsSinceEpoch.toString(),
                                borrowerId: tool.borrowedById ?? 'external',
                                borrowerName: tool.borrowedBy ?? 'Unknown',
                                borrowerPhone: tool.borrowerPhone,
                                borrowerEmail: tool.borrowerEmail,
                                borrowDate: tool.borrowDate ??
                                    tool.returnDate
                                        ?.subtract(const Duration(days: 7)) ??
                                    now,
                                dueDate: tool.returnDate ?? now,
                                returnDate: now,
                                notes: notesController.text.trim().isNotEmpty
                                    ? notesController.text.trim()
                                    : null,
                              );

                              await _firestoreService.addBorrowHistory(
                                  tool.id, historyEntry);

                              final updatedTool = tool.copyWith(
                                isBorrowed: false,
                                borrowDate: null,
                                returnDate: null,
                                borrowedBy: null,
                                borrowedById: null,
                                borrowerPhone: null,
                                borrowerEmail: null,
                              );

                              await _firestoreService.updateTool(updatedTool);
                              await notificationService
                                  .cancelToolNotifications(tool);

                              AppLogger.info('Tool returned: ${tool.name}');

                              if (dialogContext.mounted) {
                                Navigator.of(dialogContext).pop();
                              }
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        l10n.toolReturnedSuccess(tool.name)),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            } catch (e) {
                              AppLogger.error(
                                  'Error returning tool: ${tool.name}', e);
                              if (dialogContext.mounted) {
                                setDialogState(() {
                                  isProcessing = false;
                                });
                              }
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text(l10n.errorReturningTool('$e')),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                    child: isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.markAsReturned),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      notesController.dispose();
    }
  }
}

class _SummaryStatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;

  const _SummaryStatCard({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(height: 4),
              Text(
                '$count',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
