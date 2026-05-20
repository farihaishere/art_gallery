import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/artwork_model.dart';
import '../providers/locale_provider.dart';
import 'package:provider/provider.dart';

class GlassmorphicContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blur;
  final Color borderCol;
  final Color bgCol;
  final EdgeInsetsGeometry? padding;

  const GlassmorphicContainer({
    super.key,
    required this.child,
    this.borderRadius = 16,
    this.blur = 15,
    this.borderCol = const Color(0x20FFFFFF),
    this.bgCol = const Color(0x10FFFFFF),
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: bgCol,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: borderCol, width: 1.2),
          ),
          child: child,
        ),
      ),
    );
  }
}

class ArtworkGridCard extends StatelessWidget {
  final ArtworkModel artwork;
  final VoidCallback onTap;
  final Widget? trailing;

  const ArtworkGridCard({
    super.key,
    required this.artwork,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final loc = Provider.of<LocaleProvider>(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Hero(
                    tag: 'artwork_${artwork.id}',
                    child: CachedNetworkImage(
                      imageUrl: artwork.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: isDark ? Colors.grey[900] : Colors.grey[200],
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: isDark ? Colors.grey[900] : Colors.grey[200],
                        child: const Icon(Icons.broken_image, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        artwork.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        artwork.artistName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF2C2C35) : const Color(0xFFE2E2EC),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              artwork.category,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            artwork.isForSale
                                ? '\$${artwork.price.toStringAsFixed(2)}'
                                : loc.translate('display_only'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: artwork.isForSale
                                  ? (isDark ? const Color(0xFFFFD700) : Colors.green[800])
                                  : theme.textTheme.bodyMedium?.color,
                              fontWeight: artwork.isForSale ? FontWeight.bold : FontWeight.normal,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
            if (trailing != null)
              Positioned(
                top: 8,
                right: 8,
                child: trailing!,
              ),
          ],
        ),
      ),
    );
  }
}

class PulseLikeButton extends StatefulWidget {
  final bool isLiked;
  final VoidCallback onToggle;
  final int count;

  const PulseLikeButton({
    super.key,
    required this.isLiked,
    required this.onToggle,
    required this.count,
  });

  @override
  State<PulseLikeButton> createState() => _PulseLikeButtonState();
}

class _PulseLikeButtonState extends State<PulseLikeButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0), weight: 50),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPress() {
    _controller.reset();
    _controller.forward();
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onPress,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: _scaleAnimation,
            child: Icon(
              widget.isLiked ? Icons.favorite : Icons.favorite_border,
              color: widget.isLiked ? Colors.red : Colors.grey,
              size: 24,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${widget.count}',
            style: TextStyle(
              color: widget.isLiked ? Colors.red[300] : Colors.grey,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationBanner extends StatefulWidget {
  final String title;
  final String message;
  final String type;
  final VoidCallback onDismiss;

  const NotificationBanner({
    super.key,
    required this.title,
    required this.message,
    required this.type,
    required this.onDismiss,
  });

  @override
  State<NotificationBanner> createState() => _NotificationBannerState();
}

class _NotificationBannerState extends State<NotificationBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();

    // Auto dismiss after 3.2 seconds
    Future.delayed(const Duration(milliseconds: 3200), () {
      if (mounted) {
        _controller.reverse().then((_) => widget.onDismiss());
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    IconData getIcon() {
      switch (widget.type) {
        case 'like':
          return Icons.favorite;
        case 'comment':
          return Icons.comment;
        case 'upload':
          return Icons.cloud_upload;
        case 'follow':
          return Icons.person_add;
        default:
          return Icons.notifications;
      }
    }

    Color getIconColor() {
      switch (widget.type) {
        case 'like':
          return Colors.red;
        case 'comment':
          return Colors.blue;
        case 'upload':
          return Colors.green;
        case 'follow':
          return Colors.orange;
        default:
          return theme.colorScheme.primary;
      }
    }

    return SlideTransition(
      position: _offsetAnimation,
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: EdgeInsets.only(
            top: media.padding.top + 8,
            left: 16,
            right: 16,
          ),
          child: GlassmorphicContainer(
            borderRadius: 16,
            bgCol: isDark ? const Color(0xE01E1E24) : const Color(0xE0FFFFFF),
            borderCol: isDark ? const Color(0x30FFFFFF) : const Color(0x20000000),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: getIconColor().withOpacity(0.1),
                  child: Icon(getIcon(), color: getIconColor()),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    _controller.reverse().then((_) => widget.onDismiss());
                  },
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
