import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/models/translation.dart';
import 'package:frontend/state/translation_history_cubit.dart';
import 'package:frontend/widgets/history_item.dart';

class HistoryScreen extends StatefulWidget {
  final bool favoritesOnly;

  const HistoryScreen({super.key, this.favoritesOnly = false});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<TranslationHistory> _getFilteredTranslations(
    List<TranslationHistory> translations,
  ) {
    var filtered = translations;

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered
          .where(
            (translation) =>
                translation.sourceText.toLowerCase().contains(query) ||
                translation.targetText.toLowerCase().contains(query),
          )
          .toList();
    }

    if (widget.favoritesOnly || _tabController.index == 1) {
      filtered = filtered
          .where((translation) => translation.isFavorite)
          .toList();
    }

    return filtered;
  }

  Future<void> _copyTranslation(
    BuildContext context,
    TranslationHistory translation,
  ) async {
    await Clipboard.setData(ClipboardData(text: translation.targetText));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Translation copied')));
  }

  Future<void> _clearHistory(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('All saved translations will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<TranslationHistoryCubit>().clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            const SizedBox(height: 16),
            _buildSearchBar(),
            if (!widget.favoritesOnly) ...[
              const SizedBox(height: 12),
              _buildTabs(),
            ],
            const SizedBox(height: 8),
            Expanded(
              child:
                  BlocBuilder<
                    TranslationHistoryCubit,
                    List<TranslationHistory>
                  >(
                    builder: (context, translations) {
                      final filtered = _getFilteredTranslations(translations);

                      if (filtered.isEmpty) {
                        return _buildEmptyState();
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final translation = filtered[index];
                          return HistoryItem(
                            translation: translation,
                            onToggleFavorite: () => context
                                .read<TranslationHistoryCubit>()
                                .toggleFavorite(translation.id),
                            onCopy: () =>
                                _copyTranslation(context, translation),
                            onDelete: () => context
                                .read<TranslationHistoryCubit>()
                                .deleteTranslation(translation.id),
                          );
                        },
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
        Row(
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFF2974FF),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'History',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ],
      ),
          const Spacer(),
          if (!widget.favoritesOnly)
            GestureDetector(
              onTap: () => _clearHistory(context),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: Colors.grey,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(Icons.search_rounded, size: 20, color: Colors.grey.shade500),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: widget.favoritesOnly
                      ? 'Search favorites'
                      : 'Search translations',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                ),
                style: const TextStyle(fontSize: 15),
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
              ),
            ),
            if (_searchQuery.isNotEmpty)
              GestureDetector(
                onTap: () {
                  setState(() => _searchQuery = '');
                },
                child: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: Colors.grey.shade500,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            color: const Color(0xFFEEF2FF),
            borderRadius: BorderRadius.circular(12),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          labelColor: const Color(0xFF2974FF),
          unselectedLabelColor: Colors.grey.shade600,
          labelStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          dividerColor: Colors.transparent,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Favorites'),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final isFavorites = widget.favoritesOnly || _tabController.index == 1;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isFavorites ? Icons.star_border_rounded : Icons.history_rounded,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            isFavorites ? 'No favorites yet' : 'No translations yet',
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
