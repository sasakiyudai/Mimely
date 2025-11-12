import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/filter.dart';
import '../create/create_screen.dart';

/// Modify Filter Screen
/// Allows users to edit existing filter prompts to make personalized versions
class ModifyFilterScreen extends ConsumerStatefulWidget {
  final Filter filter;

  const ModifyFilterScreen({
    super.key,
    required this.filter,
  });

  @override
  ConsumerState<ModifyFilterScreen> createState() => _ModifyFilterScreenState();
}

class _ModifyFilterScreenState extends ConsumerState<ModifyFilterScreen> {
  late TextEditingController _promptController;
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _promptController = TextEditingController(text: widget.filter.promptTemplate);
    _nameController = TextEditingController(text: '${widget.filter.name} (Modified)');
    _descriptionController = TextEditingController(text: widget.filter.description);
  }

  @override
  void dispose() {
    _promptController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _generatePreview() {
    // Create a modified filter
    final modifiedFilter = widget.filter.copyWith(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      promptTemplate: _promptController.text.trim(),
    );

    // Navigate to Create screen with modified filter
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateScreen(
          preselectedFilter: modifiedFilter,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.modifyGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.auto_awesome,
                                size: 16,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Modify Mode',
                                style: AppTextStyles.captionMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          color: AppColors.primary,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Customize Filter',
                          style: AppTextStyles.h1.copyWith(
                            color: AppColors.textPrimary,
                            fontSize: 26,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Edit the filter to make it your own',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Original filter preview
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Original filter info
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.lightbulb_outline,
                                    size: 20,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Original Filter',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                widget.filter.name,
                                style: AppTextStyles.h4,
                              ),
                              if (widget.filter.description != null &&
                                  widget.filter.description!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  widget.filter.description!,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Name field
                        Text(
                          'Filter Name',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: 'Enter filter name',
                            prefixIcon: Icon(Icons.label_outline),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Description field
                        Text(
                          'Description (Optional)',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _descriptionController,
                          decoration: InputDecoration(
                            hintText: 'Describe your filter',
                            prefixIcon: Icon(Icons.description_outlined),
                          ),
                          maxLines: 2,
                        ),

                        const SizedBox(height: 20),

                        // Prompt editing area
                        Text(
                          'AI Prompt',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.2),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Edit the prompt below to customize how AI generates your meme',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _promptController,
                          decoration: InputDecoration(
                            hintText: 'Enter AI prompt',
                            prefixIcon: Icon(Icons.auto_awesome),
                          ),
                          maxLines: 6,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom actions
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 12,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _promptController.text.trim().isNotEmpty &&
                                _nameController.text.trim().isNotEmpty
                            ? _generatePreview
                            : null,
                        icon: const Icon(Icons.preview),
                        label: const Text('Generate Preview'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 54),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'You can save this filter after generating',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
