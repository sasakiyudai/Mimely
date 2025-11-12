import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/filter.dart';
import '../../providers/repository_providers.dart';
import '../create/create_screen.dart';

class FilterDetailScreen extends ConsumerStatefulWidget {
  final String filterId;

  const FilterDetailScreen({
    super.key,
    required this.filterId,
  });

  @override
  ConsumerState<FilterDetailScreen> createState() => _FilterDetailScreenState();
}

class _FilterDetailScreenState extends ConsumerState<FilterDetailScreen> {
  Filter? _filter;
  bool _isLoading = true;
  bool _isLiked = false;
  bool _isLikeLoading = false;

  @override
  void initState() {
    super.initState();
    _loadFilter();
  }

  Future<void> _loadFilter() async {
    try {
      final filterRepo = ref.read(filterRepositoryProvider);
      final filter = await filterRepo.getFilterById(widget.filterId);

      if (mounted) {
        setState(() {
          _filter = filter;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleLike() async {
    if (_filter == null) return;

    setState(() {
      _isLikeLoading = true;
    });

    try {
      final filterRepo = ref.read(filterRepositoryProvider);

      if (_isLiked) {
        await filterRepo.unlikeFilter(_filter!.id);
      } else {
        await filterRepo.likeFilter(_filter!.id);
      }

      setState(() {
        _isLiked = !_isLiked;
        _filter = Filter(
          id: _filter!.id,
          creatorId: _filter!.creatorId,
          name: _filter!.name,
          description: _filter!.description,
          promptTemplate: _filter!.promptTemplate,
          thumbnailUrl: _filter!.thumbnailUrl,
          category: _filter!.category,
          aiProvider: _filter!.aiProvider,
          aiModel: _filter!.aiModel,
          settings: _filter!.settings,
          usedCount: _filter!.usedCount,
          likeCount: _isLiked ? _filter!.likeCount + 1 : _filter!.likeCount - 1,
          trendScore: _filter!.trendScore,
          isPublic: _filter!.isPublic,
          isFeatured: _filter!.isFeatured,
          createdAt: _filter!.createdAt,
          updatedAt: _filter!.updatedAt,
        );
        _isLikeLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLikeLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to ${_isLiked ? 'unlike' : 'like'}: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _navigateToCreate() {
    if (_filter == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateScreen(preselectedFilter: _filter),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filter == null
              ? _buildErrorState()
              : CustomScrollView(
                  slivers: [
                    _buildAppBar(),
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Thumbnail
                          _buildThumbnail(),

                          // Info section
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Name
                                Text(
                                  _filter!.name,
                                  style: AppTextStyles.h2,
                                ),
                                const SizedBox(height: 8),

                                // Stats
                                Row(
                                  children: [
                                    Icon(
                                      Icons.replay,
                                      size: 16,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${_filter!.usedCount} uses',
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Icon(
                                      Icons.favorite,
                                      size: 16,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${_filter!.likeCount} likes',
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),

                                // Description
                                if (_filter!.description != null) ...[
                                  Text(
                                    'Description',
                                    style: AppTextStyles.h4,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _filter!.description!,
                                    style: AppTextStyles.body,
                                  ),
                                  const SizedBox(height: 24),
                                ],

                                // Category
                                if (_filter!.category != null) ...[
                                  Text(
                                    'Category',
                                    style: AppTextStyles.h4,
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: AppColors.primary),
                                    ),
                                    child: Text(
                                      _filter!.category!,
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                ],

                                // AI Provider
                                Text(
                                  'AI Provider',
                                  style: AppTextStyles.h4,
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          Icons.auto_awesome,
                                          color: AppColors.primary,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _filter!.aiProvider.name.toUpperCase(),
                                              style: AppTextStyles.bodyMedium,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Model: ${_filter!.aiModel}',
                                              style: AppTextStyles.caption.copyWith(
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // Prompt Template
                                Text(
                                  'Prompt Template',
                                  style: AppTextStyles.h4,
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.inputBackground,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Text(
                                    _filter!.promptTemplate,
                                    style: AppTextStyles.body.copyWith(
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Bottom padding
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 100),
                    ),
                  ],
                ),
      bottomNavigationBar: _filter != null ? _buildBottomBar() : null,
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      elevation: 0,
      backgroundColor: AppColors.surface,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.pop(),
      ),
      actions: [
        IconButton(
          icon: Icon(
            _isLiked ? Icons.favorite : Icons.favorite_outline,
            color: _isLiked ? AppColors.error : AppColors.textPrimary,
          ),
          onPressed: _isLikeLoading ? null : _toggleLike,
        ),
        IconButton(
          icon: const Icon(Icons.share_outlined),
          onPressed: () {
            // Share filter
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Share filter coming soon')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildThumbnail() {
    if (_filter!.thumbnailUrl == null) {
      return Container(
        width: double.infinity,
        height: 300,
        color: AppColors.inputBackground,
        child: Icon(
          Icons.filter_vintage,
          size: 64,
          color: AppColors.textTertiary,
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: _filter!.thumbnailUrl!,
      width: double.infinity,
      height: 300,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        color: AppColors.inputBackground,
        child: const Center(child: CircularProgressIndicator()),
      ),
      errorWidget: (context, url, error) => Container(
        color: AppColors.inputBackground,
        child: Icon(
          Icons.filter_vintage,
          size: 64,
          color: AppColors.textTertiary,
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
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
      child: SafeArea(
        child: ElevatedButton(
          onPressed: _navigateToCreate,
          child: const Text('Use This Filter'),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 24),
            Text(
              'Filter not found',
              style: AppTextStyles.h3,
            ),
            const SizedBox(height: 8),
            Text(
              'This filter may have been removed',
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.pop(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}
