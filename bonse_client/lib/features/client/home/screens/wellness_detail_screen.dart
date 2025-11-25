import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../app/theme/colors.dart';
import '../../../../app/theme/text_styles.dart';
import '../../../../core/models/wellness_content.dart';
import '../providers/wellness_provider.dart';

class WellnessDetailScreen extends StatefulWidget {
  final String contentId;

  const WellnessDetailScreen({
    super.key,
    required this.contentId,
  });

  @override
  State<WellnessDetailScreen> createState() => _WellnessDetailScreenState();
}

class _WellnessDetailScreenState extends State<WellnessDetailScreen> {
  WellnessContent? _content;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  Future<void> _loadContent() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final wellnessProvider =
          Provider.of<WellnessProvider>(context, listen: false);
      final content =
          await wellnessProvider.getContentById(widget.contentId);

      setState(() {
        _content = content;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load content: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 16),
            Text(_error!, style: AppTextStyles.bodyMedium),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadContent,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_content == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.spa_outlined, size: 48, color: AppColors.gray400),
            const SizedBox(height: 16),
            Text(
              'Content not found',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.gray500),
            ),
          ],
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        // App bar with image
        SliverAppBar(
          expandedHeight: 250,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: _content!.imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: _content!.imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppColors.primaryLight,
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.primaryLight,
                      child: Icon(Icons.spa, size: 80, color: AppColors.primary),
                    ),
                  )
                : Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary,
                          AppColors.secondary,
                        ],
                      ),
                    ),
                    child: Icon(Icons.spa, size: 80, color: Colors.white),
                  ),
          ),
        ),

        // Content
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category and type badges
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        _content!.categoryDisplayName,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.gray200,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        _content!.contentTypeDisplayName,
                        style: TextStyle(
                          color: AppColors.gray600,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    if (_content!.durationMinutes != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.gray200,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.timer, size: 14, color: AppColors.gray600),
                            const SizedBox(width: 4),
                            Text(
                              '${_content!.durationMinutes} min',
                              style: TextStyle(
                                color: AppColors.gray600,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 16),

                // Title
                Text(
                  _content!.title,
                  style: AppTextStyles.h3,
                ),

                const SizedBox(height: 12),

                // Description
                Text(
                  _content!.description,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.gray600,
                  ),
                ),

                // Video player placeholder
                if (_content!.contentType == ContentType.video &&
                    _content!.videoUrl != null) ...[
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      color: AppColors.gray900,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: IconButton(
                        icon: Icon(
                          Icons.play_circle_filled,
                          size: 64,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          // TODO: Play video
                        },
                      ),
                    ),
                  ),
                ],

                // Article content
                if (_content!.articleContent != null &&
                    _content!.articleContent!.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    _content!.articleContent!,
                    style: AppTextStyles.bodyMedium.copyWith(
                      height: 1.6,
                    ),
                  ),
                ],

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
