import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:my_tool_shed/models/tool.dart';
import 'package:my_tool_shed/pages/community/tool_details_page.dart';
import 'package:my_tool_shed/services/firestore_service.dart';
import 'package:my_tool_shed/services/notification_service.dart';
import 'package:my_tool_shed/services/storage_service.dart';
import 'package:my_tool_shed/utils/ad_constants.dart';
import 'package:my_tool_shed/utils/date_formatter.dart';
import 'package:my_tool_shed/widgets/ad_banner_widget.dart';
import 'package:my_tool_shed/widgets/app_drawer.dart';
import 'package:my_tool_shed/widgets/tool_image.dart';

enum _ToolFilter { all, available, borrowed, overdue, shared }

class ToolsPage extends StatefulWidget {
  final Function(Locale) onLocaleChanged;

  const ToolsPage({
    super.key,
    required this.onLocaleChanged,
  });

  @override
  State<ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends State<ToolsPage> {
  final FirestoreService _firestoreService = FirestoreService();
  late final Stream<List<Tool>> _toolsStream =
      _firestoreService.getToolsStream();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  _ToolFilter _activeFilter = _ToolFilter.all;

  static const String _otherBrandSentinel = '__other__';

  final List<String> _brandOptions = const [
    'Bosch',
    'Makita',
    'DeWalt',
    'Ryobi',
    'Milwaukee',
    'Festool',
    'Metabo',
    'Hikoki',
    'Husqvarna',
    'Stihl',
    'Gardena',
    'Bahco',
    'Biltema',
    'Black+Decker',
    'Craftsman',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _supportsCameraCapture =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  List<(String, String)> _categoryOptions(AppLocalizations l10n) => [
        ('power_tools', l10n.catPowerTools),
        ('hand_tools', l10n.catHandTools),
        ('garden', l10n.catGarden),
        ('measuring', l10n.catMeasuring),
        ('painting', l10n.catPainting),
        ('automotive', l10n.catAutomotive),
        ('ladders', l10n.catLadders),
        ('other', l10n.catOther),
      ];

  List<(String, String)> _conditionOptions(AppLocalizations l10n) => [
        ('new', l10n.condNew),
        ('excellent', l10n.condExcellent),
        ('good', l10n.condGood),
        ('fair', l10n.condFair),
        ('needs_service', l10n.condNeedsService),
      ];

  String _localizedCategory(String raw, AppLocalizations l10n) {
    for (final entry in _categoryOptions(l10n)) {
      if (entry.$1 == raw || entry.$2 == raw) return entry.$2;
    }
    return raw;
  }

  String _resolveOwnerName() {
    final user = _firestoreService.currentUser;
    final displayName = user?.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }
    final emailPrefix = user?.email?.split('@').first.trim();
    if (emailPrefix != null && emailPrefix.isNotEmpty) {
      return emailPrefix;
    }
    return 'Tool Owner';
  }

  bool _isToolOverdue(Tool tool) {
    if (!tool.isBorrowed || tool.returnDate == null) return false;
    return DateFormatter.daysUntilDue(tool.returnDate!) < 0;
  }

  List<Tool> _applySearchAndFilter(List<Tool> allTools, AppLocalizations l10n) {
    final query = _searchQuery.trim().toLowerCase();

    return allTools.where((tool) {
      final matchesFilter = switch (_activeFilter) {
        _ToolFilter.all => true,
        _ToolFilter.available => !tool.isBorrowed,
        _ToolFilter.borrowed => tool.isBorrowed,
        _ToolFilter.overdue => _isToolOverdue(tool),
        _ToolFilter.shared => tool.isAvailableForCommunity,
      };
      if (!matchesFilter) return false;

      if (query.isEmpty) return true;
      final catText = tool.category != null
          ? _localizedCategory(tool.category!, l10n).toLowerCase()
          : '';
      return tool.name.toLowerCase().contains(query) ||
          (tool.brand?.toLowerCase().contains(query) ?? false) ||
          catText.contains(query) ||
          (tool.location?.toLowerCase().contains(query) ?? false) ||
          (tool.notes?.toLowerCase().contains(query) ?? false);
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  (String, Color) _getToolStatus(Tool tool, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (tool.isBorrowed && tool.returnDate != null) {
      final daysUntilDue = DateFormatter.daysUntilDue(tool.returnDate!);
      if (daysUntilDue < 0) {
        return (l10n.overdueBy(l10n.days(-daysUntilDue)), Colors.red);
      } else if (daysUntilDue <= 7) {
        return (l10n.dueIn(l10n.days(daysUntilDue)), Colors.orange);
      }
    }
    return (
      tool.isBorrowed ? l10n.borrowed : l10n.available,
      tool.isBorrowed ? Colors.blueGrey : Colors.green,
    );
  }

  Widget _buildDialogImagePreview({
    required Uint8List? pickedBytes,
    required String? existingUrl,
  }) {
    if (pickedBytes == null && (existingUrl == null || existingUrl.isEmpty)) {
      return const SizedBox.shrink();
    }

    Widget imageWidget;
    if (pickedBytes != null) {
      imageWidget = Image.memory(
        pickedBytes,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.construction, size: 40),
      );
    } else {
      imageWidget = ToolImage(
        imageUrl: existingUrl,
        fit: BoxFit.cover,
        placeholderIconSize: 40,
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        height: 120,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: imageWidget,
        ),
      ),
    );
  }

  Future<void> _showToolFormDialog({Tool? existingTool}) async {
    final l10n = AppLocalizations.of(context)!;
    final isEdit = existingTool != null;

    final nameController =
        TextEditingController(text: existingTool?.name ?? '');
    final locationController =
        TextEditingController(text: existingTool?.location ?? '');
    final notesController =
        TextEditingController(text: existingTool?.notes ?? '');
    final maintenanceNotesController =
        TextEditingController(text: existingTool?.maintenanceNotes ?? '');

    final existingBrand = existingTool?.brand?.trim();
    final isKnownBrand =
        existingBrand != null && _brandOptions.contains(existingBrand);
    String? selectedBrandDropdown = isKnownBrand
        ? existingBrand
        : (existingBrand != null && existingBrand.isNotEmpty
            ? _otherBrandSentinel
            : null);
    final customBrandController = TextEditingController(
      text: (!isKnownBrand && existingBrand != null) ? existingBrand : '',
    );

    final catOpts = _categoryOptions(l10n);
    String? selectedCategory = existingTool?.category;
    if (selectedCategory != null &&
        !catOpts.any((c) => c.$1 == selectedCategory)) {
      final matched = catOpts.where((c) => c.$2 == selectedCategory);
      selectedCategory = matched.isNotEmpty ? matched.first.$1 : 'other';
    }

    final condOpts = _conditionOptions(l10n);
    String? selectedCondition = existingTool?.condition;
    if (selectedCondition != null &&
        !condOpts.any((c) => c.$1 == selectedCondition)) {
      final matched = condOpts.where((c) => c.$2 == selectedCondition);
      selectedCondition = matched.isNotEmpty ? matched.first.$1 : 'good';
    }

    DateTime maintenanceDate =
        existingTool?.lastMaintenanceDate ?? DateTime.now();

    XFile? pickedImageFile;
    Uint8List? pickedImageBytes;
    bool isSaving = false;
    String? validationError;

    try {
      await showDialog(
        context: context,
        builder: (BuildContext dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              Future<void> pickImage(ImageSource source) async {
                try {
                  final ImagePicker picker = ImagePicker();
                  final XFile? image = await picker.pickImage(
                    source: source,
                    maxWidth: 1400,
                    imageQuality: 85,
                  );
                  if (image != null) {
                    final bytes = await image.readAsBytes();
                    if (dialogContext.mounted) {
                      setDialogState(() {
                        pickedImageFile = image;
                        pickedImageBytes = bytes;
                      });
                    }
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.couldNotSelectImage('$e'))),
                    );
                  }
                }
              }

              Future<void> pickMaintenanceDate() async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: dialogContext,
                  initialDate:
                      maintenanceDate.isAfter(now) ? now : maintenanceDate,
                  firstDate: DateTime(2000),
                  lastDate: now,
                );
                if (picked != null) {
                  setDialogState(() {
                    maintenanceDate = picked;
                  });
                }
              }

              Future<void> handleSave() async {
                final String name = nameController.text.trim();
                if (name.isEmpty) {
                  setDialogState(() {
                    validationError = l10n.pleaseEnterToolName;
                  });
                  return;
                }

                setDialogState(() {
                  isSaving = true;
                  validationError = null;
                });

                String? resolvedBrand;
                if (selectedBrandDropdown == _otherBrandSentinel) {
                  final custom = customBrandController.text.trim();
                  resolvedBrand = custom.isEmpty ? null : custom;
                } else {
                  resolvedBrand = selectedBrandDropdown;
                }

                String? imageUrl = existingTool?.imagePath;
                if (pickedImageFile != null) {
                  try {
                    final storageService = StorageService();
                    imageUrl = await storageService.uploadToolImage(
                      pickedImageFile!,
                      DateTime.now().millisecondsSinceEpoch.toString(),
                    );
                    if (isEdit &&
                        existingTool.imagePath != null &&
                        existingTool.imagePath != imageUrl) {
                      await storageService
                          .deleteToolImage(existingTool.imagePath);
                    }
                  } catch (e) {
                    if (dialogContext.mounted) {
                      setDialogState(() => isSaving = false);
                    }
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.failedToUploadImage('$e'))),
                      );
                    }
                    return;
                  }
                }

                final locText = locationController.text.trim();
                final notesText = notesController.text.trim();
                final maintNotesText = maintenanceNotesController.text.trim();

                try {
                  if (isEdit) {
                    final updatedTool = existingTool.copyWith(
                      name: name,
                      imagePath: imageUrl,
                      brand: resolvedBrand,
                      category: selectedCategory,
                      condition: selectedCondition,
                      location: locText.isEmpty ? null : locText,
                      notes: notesText.isEmpty ? null : notesText,
                      lastMaintenanceDate: maintenanceDate,
                      maintenanceNotes:
                          maintNotesText.isEmpty ? null : maintNotesText,
                      allowedBorrowers:
                          List<String>.from(existingTool.allowedBorrowers),
                    );
                    await _firestoreService.updateTool(updatedTool);
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content:
                              Text(l10n.toolUpdatedSuccess(updatedTool.name)),
                        ),
                      );
                    }
                  } else {
                    final newTool = Tool(
                      id: '',
                      name: name,
                      imagePath: imageUrl,
                      brand: resolvedBrand,
                      category: selectedCategory,
                      condition: selectedCondition,
                      location: locText.isEmpty ? null : locText,
                      notes: notesText.isEmpty ? null : notesText,
                      lastMaintenanceDate: maintenanceDate,
                      maintenanceNotes:
                          maintNotesText.isEmpty ? null : maintNotesText,
                      ownerId: _firestoreService.currentUser?.uid ?? 'unknown',
                      ownerName: _resolveOwnerName(),
                      isAvailableForCommunity: false,
                      allowedBorrowers: const [],
                      communityRating: 0.0,
                      totalCommunityRatings: 0,
                      requiresApproval: true,
                    );
                    await _firestoreService.addTool(newTool);
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.toolAddedSuccess(newTool.name)),
                        ),
                      );
                    }
                  }
                } catch (e) {
                  if (dialogContext.mounted) {
                    setDialogState(() => isSaving = false);
                  }
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isEdit
                              ? l10n.failedToUpdateTool('$e')
                              : l10n.failedToAddTool('$e'),
                        ),
                      ),
                    );
                  }
                }
              }

              return AlertDialog(
                title: Text(
                  isEdit
                      ? l10n.editToolTitle(existingTool.name)
                      : l10n.addNewTool,
                ),
                content: SizedBox(
                  width: 420,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        TextField(
                          controller: nameController,
                          decoration: InputDecoration(
                            labelText: l10n.toolName,
                            hintText: l10n.enterToolName,
                            errorText: validationError,
                            border: const OutlineInputBorder(),
                          ),
                          autofocus: !isEdit,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            labelText: l10n.brandLabel,
                            border: const OutlineInputBorder(),
                          ),
                          initialValue: selectedBrandDropdown,
                          hint: Text(l10n.selectBrandOptional),
                          items: [
                            ..._brandOptions.map(
                              (value) => DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              ),
                            ),
                            DropdownMenuItem<String>(
                              value: _otherBrandSentinel,
                              child: Text(l10n.catOther),
                            ),
                          ],
                          onChanged: isSaving
                              ? null
                              : (String? newValue) => setDialogState(
                                  () => selectedBrandDropdown = newValue),
                        ),
                        if (selectedBrandDropdown == _otherBrandSentinel) ...[
                          const SizedBox(height: 12),
                          TextField(
                            controller: customBrandController,
                            decoration: InputDecoration(
                              labelText: l10n.customBrandLabel,
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            labelText: l10n.categoryLabel,
                            border: const OutlineInputBorder(),
                          ),
                          initialValue: selectedCategory,
                          hint: Text(l10n.selectCategoryOptional),
                          items: catOpts
                              .map(
                                (c) => DropdownMenuItem<String>(
                                  value: c.$1,
                                  child: Text(c.$2),
                                ),
                              )
                              .toList(),
                          onChanged: isSaving
                              ? null
                              : (val) =>
                                  setDialogState(() => selectedCategory = val),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            labelText: l10n.condition,
                            border: const OutlineInputBorder(),
                          ),
                          initialValue: selectedCondition,
                          items: condOpts
                              .map(
                                (c) => DropdownMenuItem<String>(
                                  value: c.$1,
                                  child: Text(c.$2),
                                ),
                              )
                              .toList(),
                          onChanged: isSaving
                              ? null
                              : (val) =>
                                  setDialogState(() => selectedCondition = val),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: locationController,
                          decoration: InputDecoration(
                            labelText: l10n.location,
                            hintText: l10n.locationHint,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: notesController,
                          decoration: InputDecoration(
                            labelText: l10n.notesLabel,
                            border: const OutlineInputBorder(),
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${l10n.lastMaintenance}: ${DateFormatter.format(maintenanceDate)}',
                                style:
                                    Theme.of(dialogContext).textTheme.bodyMedium,
                              ),
                            ),
                            TextButton(
                              onPressed: isSaving ? null : pickMaintenanceDate,
                              child: Text(l10n.selectMaintenanceDate),
                            ),
                          ],
                        ),
                        TextField(
                          controller: maintenanceNotesController,
                          decoration: InputDecoration(
                            labelText: l10n.maintenanceNotes,
                            border: const OutlineInputBorder(),
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 14),
                        _buildDialogImagePreview(
                          pickedBytes: pickedImageBytes,
                          existingUrl: existingTool?.imagePath,
                        ),
                        Wrap(
                          spacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            TextButton.icon(
                              icon: const Icon(Icons.image_search),
                              label: Text(
                                isEdit ? l10n.changeImage : l10n.selectImage,
                              ),
                              onPressed: isSaving
                                  ? null
                                  : () => pickImage(ImageSource.gallery),
                            ),
                            if (_supportsCameraCapture)
                              TextButton.icon(
                                icon: const Icon(Icons.camera_alt),
                                label: Text(
                                  isEdit
                                      ? l10n.takeNewPicture
                                      : l10n.takePicture,
                                ),
                                onPressed: isSaving
                                    ? null
                                    : () => pickImage(ImageSource.camera),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed: isSaving
                        ? null
                        : () => Navigator.of(dialogContext).pop(),
                    child: Text(l10n.cancel),
                  ),
                  ElevatedButton(
                    onPressed: isSaving ? null : handleSave,
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(isEdit ? l10n.saveChanges : l10n.add),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
      customBrandController.dispose();
      locationController.dispose();
      notesController.dispose();
      maintenanceNotesController.dispose();
    }
  }

  void _deleteTool(Tool tool) {
    final l10n = AppLocalizations.of(context)!;
    bool isDeleting = false;
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> handleDelete() async {
              setDialogState(() => isDeleting = true);
              try {
                await _firestoreService.deleteTool(tool.id);
                await StorageService().deleteToolImage(tool.imagePath);
                await NotificationService().cancelToolNotifications(tool);

                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.toolDeletedSuccess(tool.name)),
                    ),
                  );
                }
              } catch (e) {
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.failedToDeleteTool('$e'))),
                  );
                }
              }
            }

            return AlertDialog(
              title: Text(l10n.deleteTool),
              content: Text(l10n.deleteToolConfirmation(tool.name)),
              actions: <Widget>[
                TextButton(
                  onPressed: isDeleting
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: isDeleting ? null : handleDelete,
                  child: isDeleting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          l10n.delete,
                          style: const TextStyle(color: Colors.red),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildFilterBar(AppLocalizations l10n) {
    final chips = <(_ToolFilter, String)>[
      (_ToolFilter.all, l10n.filterAll),
      (_ToolFilter.available, l10n.available),
      (_ToolFilter.borrowed, l10n.borrowed),
      (_ToolFilter.overdue, l10n.overdue),
      (_ToolFilter.shared, l10n.filterShared),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: l10n.searchTools,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              isDense: true,
            ),
            onChanged: (val) => setState(() => _searchQuery = val),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: chips.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final (filter, label) = chips[index];
              return FilterChip(
                label: Text(label),
                selected: _activeFilter == filter,
                onSelected: (_) {
                  setState(() {
                    _activeFilter = filter;
                  });
                },
              );
            },
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _buildToolTile(Tool tool, AppLocalizations l10n) {
    final (statusText, statusColor) = _getToolStatus(tool, context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: ToolImage(
          imageUrl: tool.imagePath,
          width: 52,
          height: 52,
          borderRadius: BorderRadius.circular(8.0),
          placeholderIconSize: 38,
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                tool.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (tool.isAvailableForCommunity)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Tooltip(
                  message: l10n.availableForCommunity,
                  child: Icon(
                    Icons.people_alt_outlined,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
          ],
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
            if (tool.isBorrowed && tool.borrowedBy != null)
              Text(l10n.borrowedBy(tool.borrowedBy!)),
            if (tool.category != null && tool.category!.isNotEmpty)
              Text(
                l10n.categoryValue(_localizedCategory(tool.category!, l10n)),
                style:
                    TextStyle(color: Theme.of(context).colorScheme.secondary),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _showToolFormDialog(existingTool: tool),
              tooltip: l10n.editTool,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => _deleteTool(tool),
              tooltip: l10n.deleteTool,
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ToolDetailsPage(
                tool: tool,
                currentUserId: _firestoreService.currentUser?.uid ?? '',
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(l10n.allTools),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
      ),
      drawer: AppDrawer(onLocaleChanged: widget.onLocaleChanged),
      body: Column(
        children: [
          _buildFilterBar(l10n),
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
                  return Center(child: Text(l10n.noToolsYet));
                }

                final filtered = _applySearchAndFilter(allTools, l10n);
                if (filtered.isEmpty) {
                  return Center(
                    child: Text(l10n.tryAdjustingSearchOrFilters),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    return _buildToolTile(filtered[index], l10n);
                  },
                );
              },
            ),
          ),
          AdBannerWidget(
            adUnitId: AdConstants.getAdUnitId(
              AdConstants.toolsBannerAdUnitId,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_tool_tools_page',
        onPressed: () => _showToolFormDialog(),
        tooltip: l10n.addTool,
        child: const Icon(Icons.add),
      ),
    );
  }
}
