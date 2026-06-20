import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/glass_decorations.dart';
import '../common/online_indicator.dart';

class NeumorphicAvatar extends StatelessWidget {
  const NeumorphicAvatar({
    super.key,
    this.imageUrl,
    this.imageFile,
    this.size = 56,
    this.showOnline = false,
    this.isOnline = false,
    this.recessed = true,
    this.onTap,
  });

  final String? imageUrl;
  final ImageProvider? imageFile;
  final double size;
  final bool showOnline;
  final bool isOnline;
  final bool recessed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(3),
            decoration: GlassDecorations.avatarRing(),
            child: ClipOval(child: _buildImage()),
          ),
          if (showOnline)
            Positioned(
              right: 2,
              bottom: 2,
              child: OnlineIndicator(isOnline: isOnline, size: size * 0.22),
            ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    if (imageFile != null) {
      return Image(
        image: imageFile!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: imageUrl!,
        fit: BoxFit.cover,
        placeholder: (_, _) => _placeholder(),
        errorWidget: (_, _, _) => _placeholder(),
      );
    }

    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.accent.withValues(alpha: 0.2),
            AppColors.glassFill,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.person_rounded,
        color: AppColors.textSecondary,
        size: size * 0.42,
      ),
    );
  }
}
