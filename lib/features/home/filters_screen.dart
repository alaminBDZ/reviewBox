import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../shared/widgets/custom_button.dart';

class FiltersScreen extends StatefulWidget {
  const FiltersScreen({super.key});

  @override
  State<FiltersScreen> createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<FiltersScreen> {
  RangeValues _priceRange = const RangeValues(0, 5000);
  int _minStars = 0;
  String _distance = 'Within 1 km';
  final Set<String> _categories = {};

  static const _distances = ['Within 1 km', 'Within 3 km', 'Within 5 km', 'Any distance'];
  static const _allCategories = ['Messes', 'Food', 'Accommodation', 'Gadgets', 'Others'];

  void _reset() {
    setState(() {
      _priceRange = const RangeValues(0, 5000);
      _minStars = 0;
      _distance = 'Within 1 km';
      _categories.clear();
    });
  }

  void _apply() {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Filters applied.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filters'),
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
          children: [
            Text('Price Range', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('৳ ${_priceRange.start.round()} - ৳ ${_priceRange.end.round()}+',
                style: theme.textTheme.bodyMedium),
            RangeSlider(
              values: _priceRange,
              min: 0,
              max: 5000,
              divisions: 20,
              activeColor: AppColors.primary,
              labels: RangeLabels('৳${_priceRange.start.round()}', '৳${_priceRange.end.round()}'),
              onChanged: (v) => setState(() => _priceRange = v),
            ),
            const SizedBox(height: 18),

            Text('Rating', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Row(
              children: List.generate(5, (i) {
                final stars = i + 1;
                final selected = _minStars == stars;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _minStars = selected ? 0 : stars),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary.withValues(alpha: 0.14) : theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: selected ? AppColors.primary : theme.dividerColor),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.star_rounded,
                              color: selected ? AppColors.primary : AppColors.star, size: 20),
                          const SizedBox(height: 2),
                          Text('$stars+',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: selected ? AppColors.primary : theme.textTheme.bodyMedium?.color)),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),

            Text('Distance', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: theme.dividerColor),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _distance,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  items: _distances.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                  onChanged: (v) => setState(() => _distance = v ?? _distance),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text('Categories', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _allCategories.map((c) {
                final selected = _categories.contains(c);
                return ChoiceChip(
                  label: Text(c),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(fontWeight: FontWeight.w700, color: selected ? Colors.white : null),
                  onSelected: (_) => setState(() {
                    selected ? _categories.remove(c) : _categories.add(c);
                  }),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(onPressed: _reset, child: const Text('Reset')),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: CustomButton(label: 'Apply', onPressed: _apply, height: 50),
              ),
            ],
          ),
        ),
      ),
    );
  }
}