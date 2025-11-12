import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/repository_providers.dart';
import '../../models/user_profile.dart';

class UserProfileScreen extends ConsumerStatefulWidget {
  final String userId;

  const UserProfileScreen({
    super.key,
    required this.userId,
  });

  @override
  ConsumerState<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends ConsumerState<UserProfileScreen> {
  UserProfile? _profile;
  bool _isLoading = true;
  bool _isFollowing = false;
  bool _isFollowActionLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final authRepo = ref.read(authRepositoryProvider);
      final profile = await authRepo.getUserProfile(widget.userId);
      final isFollowing = await authRepo.isFollowing(widget.userId);

      if (mounted) {
        setState(() {
          _profile = profile;
          _isFollowing = isFollowing;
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

  Future<void> _toggleFollow() async {
    setState(() {
      _isFollowActionLoading = true;
    });

    try {
      final authRepo = ref.read(authRepositoryProvider);

      if (_isFollowing) {
        await authRepo.unfollowUser(widget.userId);
      } else {
        await authRepo.followUser(widget.userId);
      }

      setState(() {
        _isFollowing = !_isFollowing;
        // Update follower count
        if (_profile != null) {
          _profile = UserProfile(
            id: _profile!.id,
            username: _profile!.username,
            displayName: _profile!.displayName,
            avatarUrl: _profile!.avatarUrl,
            bio: _profile!.bio,
            followersCount: _isFollowing
                ? _profile!.followersCount + 1
                : _profile!.followersCount - 1,
            followingCount: _profile!.followingCount,
            mediaCount: _profile!.mediaCount,
            createdAt: _profile!.createdAt,
            updatedAt: _profile!.updatedAt,
          );
        }
        _isFollowActionLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isFollowActionLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to ${_isFollowing ? 'unfollow' : 'follow'}: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _profile?.username ?? '',
          style: AppTextStyles.h2,
        ),
        elevation: 0,
        backgroundColor: AppColors.surface,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _profile == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.person_off_outlined,
                        size: 64,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'User not found',
                        style: AppTextStyles.h3,
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 32),

                      // Avatar
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: AppColors.primary,
                        backgroundImage: _profile!.avatarUrl != null
                            ? CachedNetworkImageProvider(_profile!.avatarUrl!)
                            : null,
                        child: (_profile!.avatarUrl == null)
                            ? Text(
                                _profile!.username?.substring(0, 1).toUpperCase() ?? 'U',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onPrimary,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // Display name or username
                      Text(
                        _profile!.displayName ?? _profile!.username ?? 'User',
                        style: AppTextStyles.h3,
                      ),
                      const SizedBox(height: 4),

                      // Username
                      if (_profile!.username != null)
                        Text(
                          '@${_profile!.username}',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),

                      // Bio
                      if (_profile!.bio != null) ...[
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 48),
                          child: Text(
                            _profile!.bio!,
                            style: AppTextStyles.body,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                      const SizedBox(height: 32),

                      // Stats
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 48),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _StatColumn(
                              label: 'Creations',
                              value: '${_profile!.mediaCount}',
                            ),
                            _StatColumn(
                              label: 'Followers',
                              value: '${_profile!.followersCount}',
                            ),
                            _StatColumn(
                              label: 'Following',
                              value: '${_profile!.followingCount}',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Follow button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: _isFollowing
                            ? OutlinedButton(
                                onPressed: _isFollowActionLoading ? null : _toggleFollow,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.textPrimary,
                                  side: BorderSide(color: AppColors.border),
                                ),
                                child: _isFollowActionLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Following'),
                              )
                            : ElevatedButton(
                                onPressed: _isFollowActionLoading ? null : _toggleFollow,
                                child: _isFollowActionLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            AppColors.onPrimary,
                                          ),
                                        ),
                                      )
                                    : const Text('Follow'),
                              ),
                      ),
                      const SizedBox(height: 32),

                      // User's creations section
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Row(
                          children: [
                            Text(
                              'Creations',
                              style: AppTextStyles.h3,
                            ),
                          ],
                        ),
                      ),

                      // Empty state
                      Padding(
                        padding: const EdgeInsets.all(48),
                        child: Column(
                          children: [
                            Icon(
                              Icons.video_library_outlined,
                              size: 64,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No creations yet',
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;

  const _StatColumn({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.numberLarge,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
