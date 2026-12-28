import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:my_tool_shed/models/tool.dart';
import 'package:my_tool_shed/pages/community/tool_details_page.dart';
import 'package:my_tool_shed/services/community_service.dart';
import 'package:my_tool_shed/widgets/community/tool_card.dart';

class CommunityToolsPage extends StatefulWidget {
  const CommunityToolsPage({super.key});

  @override
  State<CommunityToolsPage> createState() => _CommunityToolsPageState();
}

class _CommunityToolsPageState extends State<CommunityToolsPage> {
  final CommunityService _communityService = CommunityService();
  late Stream<List<Tool>> _communityToolsStream =
      _communityService.getCommunityTools();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _sortBy = 'rating';

  List<Tool> _filterAndSortTools(List<Tool> tools) {
    final query = _searchQuery.trim().toLowerCase();
    final filteredTools = query.isEmpty
        ? List<Tool>.from(tools)
        : tools.where((tool) {
            final name = tool.name.toLowerCase();
            final brand = tool.brand?.toLowerCase() ?? '';
            final owner = tool.ownerName.toLowerCase();
            return name.contains(query) ||
                brand.contains(query) ||
                owner.contains(query);
          }).toList();

    switch (_sortBy) {
      case 'rating':
        filteredTools
            .sort((a, b) => b.communityRating.compareTo(a.communityRating));
        break;
      case 'name':
        filteredTools.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case 'brand':
        filteredTools.sort((a, b) {
          final aBrand = (a.brand ?? '').toLowerCase();
          final bBrand = (b.brand ?? '').toLowerCase();
          return aBrand.compareTo(bBrand);
        });
        break;
    }

    return filteredTools;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return StreamBuilder<List<Tool>>(
      stream: _communityToolsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(l10n.errorLoadingTools('${snapshot.error}')),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _communityToolsStream =
                          _communityService.getCommunityTools();
                    });
                  },
                  child: Text(l10n.retry),
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final allTools = snapshot.data!;
        final tools = _filterAndSortTools(allTools);

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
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
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  PopupMenuButton<String>(
                    tooltip: l10n.sortTools,
                    onSelected: (value) {
                      setState(() {
                        _sortBy = value;
                      });
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'rating',
                        child: Text(l10n.sortByRating),
                      ),
                      PopupMenuItem(
                        value: 'name',
                        child: Text(l10n.sortByName),
                      ),
                      PopupMenuItem(
                        value: 'brand',
                        child: Text(l10n.sortByBrand),
                      ),
                    ],
                    child: const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Icon(Icons.sort),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: tools.isEmpty
                  ? Center(
                      child: Text(
                        allTools.isEmpty
                            ? l10n.noToolsFound
                            : l10n.tryAdjustingSearchOrFilters,
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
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
                                  currentUserId:
                                      FirebaseAuth.instance.currentUser?.uid ??
                                          '',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
