import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/filter.dart';
import '../../models/media_asset.dart';
import '../../models/generated_media.dart';
import '../../providers/repository_providers.dart';

class GenerationScreen extends ConsumerStatefulWidget {
  final File sourceFile;
  final bool isVideo;
  final Filter filter;

  const GenerationScreen({
    super.key,
    required this.sourceFile,
    required this.isVideo,
    required this.filter,
  });

  @override
  ConsumerState<GenerationScreen> createState() => _GenerationScreenState();
}

class _GenerationScreenState extends ConsumerState<GenerationScreen> {
  GenerationState _state = GenerationState.uploading;
  String? _errorMessage;
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    _startGeneration();
  }

  Future<void> _startGeneration() async {
    try {
      // Step 1: Upload source media
      setState(() {
        _state = GenerationState.uploading;
        _progress = 0.1;
      });

      final storageRepo = ref.read(storageRepositoryProvider);
      final mediaPath = await storageRepo.uploadMediaAsset(widget.sourceFile);

      setState(() => _progress = 0.2);

      // Step 2: Create media asset record in database
      final mediaAssetRepo = ref.read(mediaAssetRepositoryProvider);
      final fileSize = await widget.sourceFile.length();

      final mediaAsset = await mediaAssetRepo.createAsset(
        storagePath: mediaPath,
        fileType: widget.isVideo ? FileType.video : FileType.image,
        fileSize: fileSize,
      );

      setState(() => _progress = 0.3);

      // Step 3: Start AI generation via Edge Function
      setState(() {
        _state = GenerationState.generating;
        _progress = 0.4;
      });

      final aiService = ref.read(aiGenerationServiceProvider);
      final generatedMediaId = await aiService.generateMedia(
        mediaAssetId: mediaAsset.id,
        filterId: widget.filter.id,
      );

      // Step 4: Poll for generation completion
      await for (final status in aiService.pollGenerationStatus(generatedMediaId)) {
        if (!mounted) break;

        // Update progress based on status
        double newProgress = _progress;
        switch (status.status) {
          case GenerationStatus.pending:
            newProgress = 0.5;
            break;
          case GenerationStatus.processing:
            newProgress = 0.7;
            break;
          case GenerationStatus.completed:
            newProgress = 1.0;
            setState(() {
              _state = GenerationState.completed;
              _progress = newProgress;
            });

            // Navigate to detail screen after short delay
            await Future.delayed(const Duration(milliseconds: 800));
            if (mounted) {
              context.go('/main/detail/${status.id}');
            }
            return;
          case GenerationStatus.failed:
            throw Exception(status.errorMessage ?? 'Generation failed');
        }

        setState(() => _progress = newProgress);
      }
    } catch (e) {
      setState(() {
        _state = GenerationState.error;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Prevent back button during generation
        return _state == GenerationState.error || _state == GenerationState.completed;
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStateWidget(),
                  const SizedBox(height: 32),
                  _buildMessage(),
                  const SizedBox(height: 48),
                  _buildProgress(),
                  if (_state == GenerationState.error) ...[
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Go Back'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStateWidget() {
    switch (_state) {
      case GenerationState.uploading:
      case GenerationState.generating:
      case GenerationState.saving:
        return LoadingAnimationWidget.staggeredDotsWave(
          color: AppColors.primary,
          size: 64,
        );

      case GenerationState.completed:
        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.check,
            size: 48,
            color: AppColors.onPrimary,
          ),
        );

      case GenerationState.error:
        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            Icons.error_outline,
            size: 48,
            color: AppColors.error,
          ),
        );
    }
  }

  Widget _buildMessage() {
    String message;
    switch (_state) {
      case GenerationState.uploading:
        message = 'Uploading your media...';
        break;
      case GenerationState.generating:
        message = 'AI is creating your meme...';
        break;
      case GenerationState.saving:
        message = 'Saving your creation...';
        break;
      case GenerationState.completed:
        message = 'Your meme is ready!';
        break;
      case GenerationState.error:
        message = 'Generation failed';
        break;
    }

    return Column(
      children: [
        Text(
          message,
          style: AppTextStyles.h3,
          textAlign: TextAlign.center,
        ),
        if (_state == GenerationState.error && _errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            _errorMessage!,
            style: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        if (_state == GenerationState.generating) ...[
          const SizedBox(height: 8),
          Text(
            'This may take a few moments',
            style: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProgress() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _progress,
            minHeight: 8,
            backgroundColor: AppColors.inputBackground,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${(_progress * 100).toInt()}%',
          style: AppTextStyles.captionMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

enum GenerationState {
  uploading,
  generating,
  saving,
  completed,
  error,
}
