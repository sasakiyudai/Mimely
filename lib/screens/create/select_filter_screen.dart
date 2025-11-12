import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/filter.dart';
import '../../providers/repository_providers.dart';
import 'generation_screen.dart';

class SelectFilterScreen extends ConsumerStatefulWidget {
  final File sourceFile;
  final bool isVideo;
  final Filter? preselectedFilter;

  const SelectFilterScreen({
    super.key,
    required this.sourceFile,
    required this.isVideo,
    this.preselectedFilter,
  });

  @override
  ConsumerState<SelectFilterScreen> createState() => _SelectFilterScreenState();
}

class _SelectFilterScreenState extends ConsumerState<SelectFilterScreen> {
  String _selectedCategory = 'All';
  Filter? _selectedFilter;

  @override
  void initState() {
    super.initState();
    // Auto-select preselected filter if provided
    if (widget.preselectedFilter != null) {
      _selectedFilter = widget.preselectedFilter;
      // Auto-navigate to generation if filter is preselected
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _navigateToGeneration();
        }
      });
    }
  }

  void _navigateToGeneration() {
    if (_selectedFilter != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => GenerationScreen(
            sourceFile: widget.sourceFile,
            isVideo: widget.isVideo,
            filter: _selectedFilter!,
          ),
        ),
      );
    }
  }

  final List<String> _categories = [
    'All',
    'Meme',
    'Artistic',
    'Animation',
    'Trending',
  ];

  @override
  Widget build(BuildContext context) {
    final filtersAsync = ref.watch(trendingFiltersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Select Filter',
          style: AppTextStyles.h2,
        ),
        elevation: 0,
        backgroundColor: AppColors.surface,
      ),
      body: Column(
        children: [
          // Category selector
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;

                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedCategory = category);
                    }
                  },
                  backgroundColor: AppColors.inputBackground,
                  selectedColor: AppColors.primary,
                  labelStyle: AppTextStyles.buttonSmall.copyWith(
                    color: isSelected ? AppColors.onPrimary : AppColors.textPrimary,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                );
              },
            ),
          ),

          // Filters grid
          Expanded(
            child: filtersAsync.when(
              data: (filters) {
                if (filters.isEmpty) {
                  return Center(
                    child: Text(
                      'No filters available',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: filters.length,
                  itemBuilder: (context, index) {
                    final filter = filters[index];
                    final isSelected = _selectedFilter?.id == filter.id;

                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedFilter = filter);
                      },
                      child: _FilterCard(
                        filter: filter,
                        isSelected: isSelected,
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => Center(
                child: Text(
                  'Failed to load filters',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),

          // Continue button
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(
                  color: AppColors.divider,
                  width: 1,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton(
                  onPressed: _selectedFilter != null
                      ? () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => GenerationScreen(
                                sourceFile: widget.sourceFile,
                                isVideo: widget.isVideo,
                                filter: _selectedFilter!,
                              ),
                            ),
                          );
                        }
                      : null,
                  child: Text(
                    _selectedFilter != null
                        ? 'Generate with ${_selectedFilter!.name}'
                        : 'Select a filter',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Trending filters provider (reuse from trends screen)
final trendingFiltersProvider =
    FutureProvider.autoDispose<List<Filter>>((ref) async {
  final repo = ref.watch(filterRepositoryProvider);
  return await repo.getTrendingFilters(limit: 20);
});

class _FilterCard extends StatelessWidget {
  final Filter filter;
  final bool isSelected;

  const _FilterCard({
    required this.filter,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.inputBackground,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
              ),
              child: filter.thumbnailUrl != null
                  ? ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                      child: Image.network(
                        filter.thumbnailUrl!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Center(
                      child: Icon(
                        Icons.filter_vintage,
                        size: 32,
                        color: AppColors.textSecondary,
                      ),
                    ),
            ),
          ),

          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    filter.name,
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.repeat,
                        size: 10,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${filter.usedCount}',
                        style: AppTextStyles.caption.copyWith(fontSize: 9),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
