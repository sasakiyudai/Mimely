import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/generated_media.dart';
import '../../models/comment.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/comment_item.dart';
import '../../widgets/media_player.dart';
import '../create/create_screen.dart';
import '../filters/filter_detail_screen.dart';
import '../filters/modify_filter_screen.dart';
import '../profile/user_profile_screen.dart';

class MemeDetailScreen extends ConsumerStatefulWidget {
  final String memeId;

  const MemeDetailScreen({
    super.key,
    required this.memeId,
  });

  @override
  ConsumerState<MemeDetailScreen> createState() => _MemeDetailScreenState();
}

class _MemeDetailScreenState extends ConsumerState<MemeDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  bool _isLiked = false;
  bool _isSubmittingComment = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _toggleLike(GeneratedMedia media) async {
    setState(() => _isLiked = !_isLiked);

    try {
      final repo = ref.read(generatedMediaRepositoryProvider);
      if (_isLiked) {
        await repo.likeMedia(media.id);
      } else {
        await repo.unlikeMedia(media.id);
      }
      // Refresh the data
      ref.invalidate(memeDetailProvider(widget.memeId));
    } catch (e) {
      setState(() => _isLiked = !_isLiked);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update like: $e')),
        );
      }
    }
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSubmittingComment = true);

    try {
      final repo = ref.read(generatedMediaRepositoryProvider);
      await repo.addComment(widget.memeId, text);
      _commentController.clear();
      ref.invalidate(commentsProvider(widget.memeId));
      if (mounted) {
        FocusScope.of(context).unfocus();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to post comment: $e')),
        );
      }
    } finally {
      setState(() => _isSubmittingComment = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final memeAsync = ref.watch(memeDetailProvider(widget.memeId));
    final commentsAsync = ref.watch(commentsProvider(widget.memeId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: memeAsync.when(
        data: (media) => CustomScrollView(
          slivers: [
            _buildAppBar(context, media),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Media display
                  MediaPlayer(
                    media: media,
                    autoPlay: true,
                  ),

                  // Actions bar
                  _buildActionsBar(media),

                  const Divider(height: 1),

                  // Filter info
                  if (media.filter != null) _buildFilterInfo(media),

                  const Divider(height: 1),

                  // Creator info
                  _buildCreatorInfo(media),

                  const Divider(height: 1, thickness: 8),

                  // Comments section
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Comments',
                      style: AppTextStyles.h3,
                    ),
                  ),
                ],
              ),
            ),

            // Comments list
            commentsAsync.when(
              data: (comments) {
                if (comments.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(48),
                      child: Center(
                        child: Text(
                          'No comments yet\nBe the first to comment!',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final comment = comments[index];
                      return CommentItem(comment: comment);
                    },
                    childCount: comments.length,
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
              error: (error, stack) => SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'Failed to load comments',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),

            // Bottom padding
            const SliverToBoxAdapter(
              child: SizedBox(height: 80),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Failed to load meme',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Error: $error',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.error,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildCommentInput(),
    );
  }

  Widget _buildAppBar(BuildContext context, GeneratedMedia media) {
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
          icon: const Icon(Icons.share_outlined),
          onPressed: () async {
            try {
              final mediaService = ref.read(mediaServiceProvider);
              await mediaService.shareMedia(media);
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to share: $e')),
                );
              }
            }
          },
        ),
        IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () {
            _showMoreOptions(context, media);
          },
        ),
      ],
    );
  }

  Widget _buildActionsBar(GeneratedMedia media) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: AppColors.divider,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Social action buttons
          Row(
            children: [
              // Like button with animation
              _ActionButton(
                icon: _isLiked ? Icons.favorite : Icons.favorite_outline,
                label: _formatCount(media.likeCount),
                color: _isLiked ? AppColors.like : AppColors.textPrimary,
                onTap: () => _toggleLike(media),
              ),
              const SizedBox(width: 24),

              // Comment button
              _ActionButton(
                icon: Icons.chat_bubble_outline,
                label: _formatCount(media.commentCount),
                color: AppColors.comment,
                onTap: () {
                  FocusScope.of(context).requestFocus();
                },
              ),
              const SizedBox(width: 24),

              // Remix count
              _ActionButton(
                icon: Icons.repeat_rounded,
                label: _formatCount(media.remixCount),
                color: AppColors.share,
                onTap: null,
              ),

              const Spacer(),

              // View count
              Row(
                children: [
                  Icon(
                    Icons.visibility_outlined,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatCount(media.viewCount),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Try It and Modify buttons
          if (media.filter != null)
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => CreateScreen(
                            preselectedFilter: media.filter,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.auto_awesome, size: 20),
                    label: const Text('Try It'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // TODO: Navigate to Modify Mode
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ModifyFilterScreen(
                            filter: media.filter!,
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Modify'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  Widget _buildFilterInfo(GeneratedMedia media) {
    final filter = media.filter!;

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => FilterDetailScreen(filterId: filter.id),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Filter thumbnail
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.inputBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: filter.thumbnailUrl != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        filter.thumbnailUrl!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : const Icon(
                      Icons.filter_vintage,
                      color: AppColors.textSecondary,
                    ),
            ),
            const SizedBox(width: 12),

            // Filter info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    filter.name,
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Used ${filter.usedCount} times',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreatorInfo(GeneratedMedia media) {
    return InkWell(
      onTap: () {
        if (media.creator != null) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => UserProfileScreen(userId: media.creator!.id),
            ),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.inputBackground,
              backgroundImage: media.creator?.avatarUrl != null
                  ? NetworkImage(media.creator!.avatarUrl!)
                  : null,
              child: media.creator?.avatarUrl == null
                  ? Icon(
                      Icons.person,
                      color: AppColors.textSecondary,
                    )
                  : null,
            ),
            const SizedBox(width: 12),

            // Creator info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    media.creator?.displayName ?? 'Unknown',
                    style: AppTextStyles.bodyMedium,
                  ),
                  if (media.creator?.username != null) ...[ const SizedBox(height: 2),
                    Text(
                      '@${media.creator!.username}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(
            color: AppColors.divider,
            width: 1,
          ),
        ),
      ),
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                decoration: InputDecoration(
                  hintText: 'Add a comment...',
                  hintStyle: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  filled: true,
                  fillColor: AppColors.inputBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _isSubmittingComment ? null : _submitComment,
              icon: _isSubmittingComment
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  void _showMoreOptions(BuildContext context, GeneratedMedia media) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.report_outlined),
              title: const Text('Report'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Report functionality coming soon')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.download_outlined),
              title: const Text('Download'),
              onTap: () async {
                Navigator.pop(context);
                try {
                  // Show loading indicator
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Downloading...'),
                      duration: Duration(seconds: 30),
                    ),
                  );

                  final mediaService = ref.read(mediaServiceProvider);
                  final filePath = await mediaService.downloadMedia(media);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Downloaded to: $filePath'),
                        backgroundColor: AppColors.primary,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to download: $e'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.link_outlined),
              title: const Text('Copy Link'),
              onTap: () async {
                Navigator.pop(context);
                try {
                  final mediaService = ref.read(mediaServiceProvider);
                  final url = mediaService.getMediaShareUrl(media);

                  // Copy to clipboard using share_plus
                  await Share.share(url, subject: 'Check out this meme!');

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Shared!'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to share: $e'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Action Button Widget
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            size: 28,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Providers
final memeDetailProvider = FutureProvider.autoDispose.family<GeneratedMedia, String>((ref, memeId) async {
  final repo = ref.watch(generatedMediaRepositoryProvider);
  final media = await repo.getMediaById(memeId);
  if (media == null) {
    throw Exception('Media not found');
  }
  return media;
});

final commentsProvider = FutureProvider.autoDispose.family<List<Comment>, String>((ref, memeId) async {
  final repo = ref.watch(generatedMediaRepositoryProvider);
  return await repo.getComments(memeId);
});
