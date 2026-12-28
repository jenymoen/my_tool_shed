import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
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

  final List<String> _brandOptions = const [
    'DeWalt',
    'Milwaukee',
    'Makita',
    'Bosch',
    'Ryobi',
    'Festool',
    'Metabo',
    'Hikoki',
    'Black+Decker',
    'Craftsman',
    'Husky',
    'Kobalt',
    'Ridgid',
    'Other',
  ];

  bool get _supportsCameraCapture =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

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

  Future<void> _showAddToolDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    String? selectedBrand;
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

              Future<void> handleAddTool() async {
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

                String? imageUrl;
                if (pickedImageFile != null) {
                  try {
                    final storageService = StorageService();
                    imageUrl = await storageService.uploadToolImage(
                      pickedImageFile!,
                      DateTime.now().millisecondsSinceEpoch.toString(),
                    );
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

                final newTool = Tool(
                  id: '',
                  name: name,
                  imagePath: imageUrl,
                  brand: selectedBrand,
                  ownerId: _firestoreService.currentUser?.uid ?? 'unknown',
                  ownerName: _resolveOwnerName(),
                  isAvailableForCommunity: false,
                  allowedBorrowers: const [],
                  communityRating: 0.0,
                  totalCommunityRatings: 0,
                  requiresApproval: true,
                  lastMaintenanceDate: DateTime.now(),
                );

                try {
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
                } catch (e) {
                  if (dialogContext.mounted) {
                    setDialogState(() => isSaving = false);
                  }
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.failedToAddTool('$e'))),
                    );
                  }
                }
              }

              return AlertDialog(
                title: Text(l10n.addNewTool),
                content: SingleChildScrollView(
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
                        autofocus: true,
                      ),
                      const SizedBox(height: 15),
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: l10n.brandLabel,
                          border: const OutlineInputBorder(),
                        ),
                        initialValue: selectedBrand,
                        hint: Text(l10n.selectBrandOptional),
                        items: _brandOptions
                            .map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: isSaving
                            ? null
                            : (String? newValue) =>
                                setDialogState(() => selectedBrand = newValue),
                      ),
                      const SizedBox(height: 15),
                      _buildDialogImagePreview(
                        pickedBytes: pickedImageBytes,
                        existingUrl: null,
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.image_search),
                        label: Text(l10n.selectImage),
                        onPressed: isSaving
                            ? null
                            : () => pickImage(ImageSource.gallery),
                      ),
                      if (_supportsCameraCapture)
                        TextButton.icon(
                          icon: const Icon(Icons.camera_alt),
                          label: Text(l10n.takePicture),
                          onPressed: isSaving
                              ? null
                              : () => pickImage(ImageSource.camera),
                        ),
                    ],
                  ),
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed:
                        isSaving ? null : () => Navigator.of(dialogContext).pop(),
                    child: Text(l10n.cancel),
                  ),
                  ElevatedButton(
                    onPressed: isSaving ? null : handleAddTool,
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.add),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
    }
  }

  Future<void> _showEditToolDetailsDialog(Tool tool) async {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: tool.name);
    String? currentSelectedBrand =
        _brandOptions.contains(tool.brand) ? tool.brand : null;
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

              Future<void> handleUpdateToolDetails() async {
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

                String? imageUrl = tool.imagePath;
                if (pickedImageFile != null) {
                  try {
                    final storageService = StorageService();
                    imageUrl = await storageService.uploadToolImage(
                      pickedImageFile!,
                      DateTime.now().millisecondsSinceEpoch.toString(),
                    );
                    if (tool.imagePath != null &&
                        tool.imagePath != imageUrl) {
                      await storageService.deleteToolImage(tool.imagePath);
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

                final updatedTool = tool.copyWith(
                  name: name,
                  imagePath: imageUrl,
                  brand: currentSelectedBrand ?? tool.brand,
                  allowedBorrowers: List<String>.from(tool.allowedBorrowers),
                );

                try {
                  await _firestoreService.updateTool(updatedTool);
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.toolUpdatedSuccess(updatedTool.name)),
                      ),
                    );
                  }
                } catch (e) {
                  if (dialogContext.mounted) {
                    setDialogState(() => isSaving = false);
                  }
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.failedToUpdateTool('$e'))),
                    );
                  }
                }
              }

              return AlertDialog(
                title: Text(l10n.editToolTitle(tool.name)),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: l10n.toolName,
                          errorText: validationError,
                          border: const OutlineInputBorder(),
                        ),
                        autofocus: true,
                      ),
                      const SizedBox(height: 15),
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: l10n.brandLabel,
                          border: const OutlineInputBorder(),
                        ),
                        initialValue: currentSelectedBrand,
                        hint: Text(l10n.selectBrandOptional),
                        items: _brandOptions
                            .map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: isSaving
                            ? null
                            : (String? newValue) => setDialogState(
                                () => currentSelectedBrand = newValue),
                      ),
                      const SizedBox(height: 15),
                      _buildDialogImagePreview(
                        pickedBytes: pickedImageBytes,
                        existingUrl: tool.imagePath,
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.image_search),
                        label: Text(l10n.changeImage),
                        onPressed: isSaving
                            ? null
                            : () => pickImage(ImageSource.gallery),
                      ),
                      if (_supportsCameraCapture)
                        TextButton.icon(
                          icon: const Icon(Icons.camera_alt),
                          label: Text(l10n.takeNewPicture),
                          onPressed: isSaving
                              ? null
                              : () => pickImage(ImageSource.camera),
                        ),
                    ],
                  ),
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed:
                        isSaving ? null : () => Navigator.of(dialogContext).pop(),
                    child: Text(l10n.cancel),
                  ),
                  ElevatedButton(
                    onPressed: isSaving ? null : handleUpdateToolDetails,
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.saveChanges),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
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
                  onPressed:
                      isDeleting ? null : () => Navigator.of(dialogContext).pop(),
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

  Widget _buildToolTile(Tool tool) {
    final l10n = AppLocalizations.of(context)!;
    final (statusText, statusColor) = _getToolStatus(tool, context);

    return ListTile(
      leading: ToolImage(
        imageUrl: tool.imagePath,
        width: 50,
        height: 50,
        borderRadius: BorderRadius.circular(8.0),
        placeholderIconSize: 40,
      ),
      title: Text(tool.name),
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
          if (tool.category != null)
            Text(
              l10n.categoryValue(tool.category!),
              style: TextStyle(color: Theme.of(context).colorScheme.secondary),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _showEditToolDetailsDialog(tool),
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
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(child: Text(l10n.noToolsYet));
                }
                final tools = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: tools.length,
                  itemBuilder: (context, index) {
                    return _buildToolTile(tools[index]);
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
        onPressed: _showAddToolDialog,
        tooltip: l10n.addTool,
        child: const Icon(Icons.add),
      ),
    );
  }
}
