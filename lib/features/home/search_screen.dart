import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import 'filters_screen.dart';
import 'place_detail_screen.dart';

class _SearchResult {
  final String name, area, category;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final List<String> tags;

  const _SearchResult(
    this.name,
    this.area,
    this.category,
    this.rating,
    this.reviewCount,
    this.distanceKm, [
    this.tags = const [],
  ]);
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _category = 'All';
  int _currentPage = 1;
  static const int _pageSize = 6;
  bool _showAutocompleteDropdown = false;

  static const _categories = ['All', 'Messes', 'Food', 'Accommodation', 'Gadgets'];

  static const _popularSuggestions = [
    'Shams Mess',
    'Kacchi Bhai GEC',
    'CU Food Court',
    'Laptop Studio CU',
    'Green Life Mess',
    'Prabartak Girls Mess',
    'Al-Madina Mess',
    'Zakir Hossain Road',
    '#FastWifi',
    '#BudgetFriendly',
    '#CleanFood',
    '#StudentDiscount',
  ];

  final List<String> _recentSearches = ['Shams Mess', 'Kacchi Bhai GEC', '#FastWifi'];

  static const _allResults = [
    _SearchResult('Laptop Studio CU', 'Gadget Store', 'Gadgets', 4.5, 85, 0.6, ['#GoodService', '#StudentDiscount']),
    _SearchResult('Tech Point', 'Gadget Store', 'Gadgets', 4.2, 60, 1.1, ['#StudentDiscount']),
    _SearchResult('CU Computer Zone', 'Gadget Store', 'Gadgets', 4.0, 44, 1.4, ['#GoodService']),
    _SearchResult('Gadget Hub', 'Gadget Store', 'Gadgets', 4.3, 37, 1.8, ['#StudentDiscount']),
    _SearchResult('Shams Mess', 'Zakir Hossain Road', 'Messes', 4.8, 340, 0.8, ['#BudgetFriendly', '#CleanFood']),
    _SearchResult('Al-Madina Mess', 'University Area', 'Messes', 4.1, 86, 1.1, ['#BudgetFriendly']),
    _SearchResult('Green Life Mess', '2 No. Gate', 'Messes', 4.5, 92, 0.9, ['#FastWifi', '#NearCampus']),
    _SearchResult('Prabartak Girls Mess', 'Prabartak', 'Messes', 4.6, 78, 2.1, ['#GirlsMess', '#ACRoom']),
    _SearchResult('Kacchi Bhai GEC', 'GEC Circle', 'Food', 4.6, 410, 2.3, ['#CleanFood', '#StudentDiscount']),
    _SearchResult('CU Food Court', 'University Area', 'Food', 4.1, 98, 0.9, ['#CleanFood', '#NearCampus']),
  ];

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      setState(() {
        _showAutocompleteDropdown = _searchFocusNode.hasFocus;
      });
    });
  }

  /// High-speed Algorithmic Autocomplete Engine
  List<String> get _autocompleteSuggestions {
    final query = _controller.text.trim().toLowerCase();
    if (query.isEmpty) {
      return [..._recentSearches, ..._popularSuggestions.where((s) => !_recentSearches.contains(s))];
    }

    final Set<String> matches = {};

    // 1. Match Exact/Prefix Titles & Tags
    for (final s in _popularSuggestions) {
      if (s.toLowerCase().contains(query)) matches.add(s);
    }

    // 2. Match Place Names & Categories
    for (final r in _allResults) {
      if (r.name.toLowerCase().contains(query)) matches.add(r.name);
      if (r.area.toLowerCase().contains(query)) matches.add(r.area);
      for (final tag in r.tags) {
        if (tag.toLowerCase().contains(query)) matches.add(tag);
      }
    }

    return matches.toList();
  }

  List<_SearchResult> get _filtered {
    final query = _controller.text.trim().toLowerCase();
    return _allResults.where((r) {
      final matchesCategory = _category == 'All' || r.category == _category;
      final matchesQuery = query.isEmpty ||
          r.name.toLowerCase().contains(query) ||
          r.area.toLowerCase().contains(query) ||
          r.tags.any((t) => t.toLowerCase().contains(query));
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _onSelectSuggestion(String text) {
    setState(() {
      _controller.text = text;
      _controller.selection = TextSelection.fromPosition(TextPosition(offset: text.length));
      _currentPage = 1;
      _showAutocompleteDropdown = false;
      _searchFocusNode.unfocus();
      if (!_recentSearches.contains(text)) {
        _recentSearches.insert(0, text);
      }
    });
  }

  Future<void> _openFilters() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const FiltersScreen()));
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final results = _filtered;
    final autocompleteList = _autocompleteSuggestions;
    final totalPages = (results.length / _pageSize).ceil();
    final safePage = _currentPage > totalPages ? (totalPages == 0 ? 1 : totalPages) : _currentPage;
    final pageItems = results.isEmpty
        ? <_SearchResult>[]
        : results.skip((safePage - 1) * _pageSize).take(_pageSize).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Container(
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: theme.dividerColor),
          ),
          child: TextField(
            controller: _controller,
            focusNode: _searchFocusNode,
            autofocus: false,
            onChanged: (_) => setState(() {
              _currentPage = 1;
              _showAutocompleteDropdown = true;
            }),
            decoration: InputDecoration(
              hintText: 'Search mess, food, gadgets, #tags...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () => setState(() {
                        _controller.clear();
                        _currentPage = 1;
                      }),
                    ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              isDense: true,
            ),
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.tune_rounded), onPressed: _openFilters),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Category Chips Row
              SizedBox(
                height: 46,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final c = _categories[i];
                    final selected = c == _category;
                    return ChoiceChip(
                      label: Text(c),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : null,
                      ),
                      onSelected: (_) => setState(() {
                        _category = c;
                        _currentPage = 1;
                      }),
                    );
                  },
                ),
              ),

              // Search Suggestions & Tags Chips Bar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  border: Border(bottom: BorderSide(color: theme.dividerColor)),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome_rounded, size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      const Text('Autocompletes: ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ..._popularSuggestions.take(6).map((s) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            label: Text(s),
                            backgroundColor: theme.colorScheme.surface,
                            labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            onPressed: () => _onSelectSuggestion(s),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),

              const Divider(height: 1),

              // Results List
              Expanded(
                child: pageItems.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.search_off_rounded, size: 48, color: Colors.grey),
                            const SizedBox(height: 12),
                            Text('No results matching "${_controller.text}"',
                                style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                            const SizedBox(height: 16),
                            const Text('Try popular searches:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: _popularSuggestions.take(5).map((s) {
                                return ActionChip(
                                  label: Text(s),
                                  onPressed: () => _onSelectSuggestion(s),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: pageItems.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => _buildResultTile(theme, pageItems[i]),
                      ),
              ),
              if (totalPages > 1) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Showing ${((safePage - 1) * _pageSize) + 1}-${((safePage - 1) * _pageSize) + pageItems.length} of ${results.length}',
                        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.chevron_left_rounded),
                            onPressed: safePage > 1
                                ? () => setState(() => _currentPage = safePage - 1)
                                : null,
                          ),
                          Text(
                            'Page $safePage of $totalPages',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                          IconButton(
                            icon: const Icon(Icons.chevron_right_rounded),
                            onPressed: safePage < totalPages
                                ? () => setState(() => _currentPage = safePage + 1)
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),

          // Real-time Autocomplete Suggestions Dropdown Overlay
          if (_showAutocompleteDropdown && autocompleteList.isNotEmpty)
            Positioned(
              top: 0,
              left: 16,
              right: 16,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(16),
                color: theme.colorScheme.surface,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 240),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    itemCount: autocompleteList.length.clamp(0, 6),
                    itemBuilder: (context, index) {
                      final item = autocompleteList[index];
                      final isRecent = _recentSearches.contains(item);
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          isRecent ? Icons.history_rounded : Icons.search_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        title: Text(
                          item,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        trailing: const Icon(Icons.north_west_rounded, size: 14, color: Colors.grey),
                        onTap: () => _onSelectSuggestion(item),
                      );
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResultTile(ThemeData theme, _SearchResult r) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        _onSelectSuggestion(r.name);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PlaceDetailScreen(
              name: r.name,
              area: r.area,
              category: r.category == 'Food' ? 'Restaurant' : (r.category == 'Messes' ? 'Mess' : 'Gadget'),
              rating: r.rating,
              reviewCount: r.reviewCount,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.forCategory(r.category).withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                r.category == 'Gadgets'
                    ? Icons.devices_rounded
                    : r.category == 'Food'
                    ? Icons.restaurant_rounded
                    : Icons.night_shelter_rounded,
                color: AppColors.forCategory(r.category),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.name, style: theme.textTheme.titleMedium),
                  Text(r.area, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: AppColors.star, size: 15),
                      const SizedBox(width: 3),
                      Text('${r.rating} (${r.reviewCount})',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      if (r.tags.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Text(r.tags.first, style: const TextStyle(fontSize: 11, color: AppColors.secondary, fontWeight: FontWeight.bold)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Text('${r.distanceKm} km', style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
