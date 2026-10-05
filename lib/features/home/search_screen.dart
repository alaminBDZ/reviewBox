import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import 'filters_screen.dart';
import 'place_detail_screen.dart';

class _SearchResult {
  final String name, area, category;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  const _SearchResult(this.name, this.area, this.category, this.rating, this.reviewCount, this.distanceKm);
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _category = 'All';
  int _currentPage = 1;
  static const int _pageSize = 4;

  static const _categories = ['All', 'Messes', 'Food', 'Accommodation', 'Gadgets'];

  static const _allResults = [
    _SearchResult('Laptop Studio CU', 'Gadget Store', 'Gadgets', 4.5, 85, 0.6),
    _SearchResult('Tech Point', 'Gadget Store', 'Gadgets', 4.2, 60, 1.1),
    _SearchResult('CU Computer Zone', 'Gadget Store', 'Gadgets', 4.0, 44, 1.4),
    _SearchResult('Gadget Hub', 'Gadget Store', 'Gadgets', 4.3, 37, 1.8),
    _SearchResult('Shams Mess', 'Zakir Hossain Road', 'Messes', 4.3, 120, 0.8),
    _SearchResult('Al-Madina Mess', 'University Area', 'Messes', 4.1, 86, 1.1),
    _SearchResult('Kacchi Bhai', 'GEC Circle', 'Food', 4.6, 214, 2.3),
    _SearchResult('CU Food Court', 'University Area', 'Food', 4.1, 98, 0.9),
  ];

  List<_SearchResult> get _filtered {
    final query = _controller.text.trim().toLowerCase();
    return _allResults.where((r) {
      final matchesCategory = _category == 'All' || r.category == _category;
      final matchesQuery = query.isEmpty || r.name.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  Future<void> _openFilters() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const FiltersScreen()));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final results = _filtered;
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
            autofocus: true,
            onChanged: (_) => setState(() => _currentPage = 1),
            decoration: InputDecoration(
              hintText: 'Search mess, food, gadgets...',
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
      body: Column(
        children: [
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
          const Divider(height: 1),
          Expanded(
            child: pageItems.isEmpty
                ? Center(
                    child: Text('No results found.',
                        style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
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
    );
  }

  Widget _buildResultTile(ThemeData theme, _SearchResult r) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(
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
      ),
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
                color: AppColors.forCategory(r.category).withOpacity(0.16),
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