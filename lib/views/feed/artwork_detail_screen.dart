import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/artwork_model.dart';
import '../../models/user_model.dart';
import '../../models/comment_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/gallery_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/collection_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/widgets.dart';
import '../profile/artist_portfolio_screen.dart';

class ArtworkDetailScreen extends StatefulWidget {
  final String artworkId;

  const ArtworkDetailScreen({super.key, required this.artworkId});

  @override
  State<ArtworkDetailScreen> createState() => _ArtworkDetailScreenState();
}

class _ArtworkDetailScreenState extends State<ArtworkDetailScreen> {
  final _commentController = TextEditingController();
  final _replyController = TextEditingController();
  String? _replyingToCommentId;

  @override
  void initState() {
    super.initState();
    // Increment view count on open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GalleryProvider>(context, listen: false).incrementViews(widget.artworkId);
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    _replyController.dispose();
    super.dispose();
  }

  void _postComment() {
    if (_commentController.text.trim().isEmpty) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final gallery = Provider.of<GalleryProvider>(context, listen: false);

    if (!auth.isLoggedIn) {
      _showLoginRequiredAlert();
      return;
    }

    final user = auth.currentUser!;
    gallery.addComment(
      widget.artworkId,
      user.id,
      user.name,
      user.profilePictureUrl,
      _commentController.text.trim(),
    );

    // Notify artist if it isn't self
    final artwork = gallery.artworks.firstWhere((a) => a.id == widget.artworkId);
    if (artwork.artistId != user.id) {
      Provider.of<NotificationProvider>(context, listen: false).addNotification(
        userId: artwork.artistId,
        title: 'New Comment',
        message: '${user.name} commented on "${artwork.title}": "${_commentController.text.trim()}"',
        type: 'comment',
      );
    }

    _commentController.clear();
    FocusScope.of(context).unfocus();
  }

  void _postReply(String parentCommentId) {
    if (_replyController.text.trim().isEmpty) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final gallery = Provider.of<GalleryProvider>(context, listen: false);

    if (!auth.isLoggedIn) {
      _showLoginRequiredAlert();
      return;
    }

    final user = auth.currentUser!;
    gallery.replyToComment(
      widget.artworkId,
      parentCommentId,
      user.id,
      user.name,
      user.profilePictureUrl,
      _replyController.text.trim(),
    );

    // Notify original comment author if it isn't self
    final comments = gallery.getCommentsForArtwork(widget.artworkId);
    final parentComment = comments.firstWhere((c) => c.id == parentCommentId);
    if (parentComment.userId != user.id) {
      Provider.of<NotificationProvider>(context, listen: false).addNotification(
        userId: parentComment.userId,
        title: 'Reply to Comment',
        message: '${user.name} replied to your comment: "${_replyController.text.trim()}"',
        type: 'comment',
      );
    }

    _replyController.clear();
    setState(() => _replyingToCommentId = null);
    FocusScope.of(context).unfocus();
  }

  void _showLoginRequiredAlert() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please log in to perform this action.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openZoomViewer(String imageUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 1.0,
              maxScale: 4.0,
              child: Hero(
                tag: 'artwork_zoom',
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openShareSheet(String title, String artworkId) {
    final link = 'https://aethergallery.com/artwork/$artworkId';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return GlassmorphicContainer(
          borderRadius: 24,
          bgCol: isDark ? const Color(0xFB16161A) : const Color(0xFBFFFFFF),
          borderCol: isDark ? const Color(0x20FFFFFF) : const Color(0x10000000),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Share Artwork',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              // Copy-to-clipboard row
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF202026) : const Color(0xFFF0F0F5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        link,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: link));
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Link copied to clipboard!'),
                            duration: Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Simulated Social Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSocialBtn('Instagram', Icons.camera_alt, Colors.pink, link),
                  _buildSocialBtn('X (Twitter)', Icons.close, Colors.black, link),
                  _buildSocialBtn('WhatsApp', Icons.chat, Colors.green, link),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSocialBtn(String name, IconData icon, Color color, String link) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Simulated sharing "$name": $link'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 8),
          Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _openCheckoutSheet(String title, double price, String artistId) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isLoggedIn) {
      _showLoginRequiredAlert();
      return;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return GlassmorphicContainer(
          borderRadius: 24,
          bgCol: isDark ? const Color(0xFB16161A) : const Color(0xFBFFFFFF),
          borderCol: isDark ? const Color(0x20FFFFFF) : const Color(0x10000000),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Checkout Simulation',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Digital ownership certificate'),
                trailing: Text('\$${price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const Divider(),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Add simulated purchase confirmation notification
                  Provider.of<NotificationProvider>(context, listen: false).addNotification(
                    userId: auth.currentUser!.id,
                    title: 'Purchase Successful',
                    message: 'Congratulations! You successfully bought "$title". Digital certificate issued.',
                    type: 'upload',
                  );

                  // Notify artist of sale
                  Provider.of<NotificationProvider>(context, listen: false).addNotification(
                    userId: artistId,
                    title: 'Artwork Sold',
                    message: 'Your artwork "$title" was purchased by ${auth.currentUser!.name} for \$${price.toStringAsFixed(2)}!',
                    type: 'like',
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('🎉 Purchase simulation completed! Certificate saved in Notifications.'),
                      duration: Duration(seconds: 3),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: const Text('Confirm Purchase'),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = Provider.of<LocaleProvider>(context);
    final gallery = Provider.of<GalleryProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final collection = Provider.of<CollectionProvider>(context);

    // Get artwork details
    final artwork = gallery.artworks.firstWhere(
      (a) => a.id == widget.artworkId,
      orElse: () => ArtworkModel(
        id: '',
        title: 'Unknown',
        description: '',
        imageUrl: '',
        artistId: '',
        artistName: '',
        artistProfilePicture: '',
        category: '',
        tags: [],
        isForSale: false,
        price: 0,
        createdAt: DateTime.now(),
      ),
    );

    if (artwork.id.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Artwork not found')),
      );
    }

    final isLiked = gallery.isLiked(artwork.id);
    final isFav = auth.isLoggedIn && collection.isFavorited(auth.currentUser!.id, artwork.id);
    final artistProfile = auth.getArtistProfile(artwork.artistId) ??
        UserModel(
          id: artwork.artistId,
          name: artwork.artistName,
          email: '',
          role: 'Artist',
          profilePictureUrl: artwork.artistProfilePicture,
          followersCount: 150,
          followingCount: 10,
        );

    final isFollowing = auth.isFollowing(artwork.artistId);
    final comments = gallery.getCommentsForArtwork(artwork.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(artwork.title),
        actions: [
          IconButton(
            icon: Icon(isFav ? Icons.bookmark : Icons.bookmark_border,
                color: isFav ? theme.colorScheme.primary : null),
            onPressed: () {
              if (!auth.isLoggedIn) {
                _showLoginRequiredAlert();
                return;
              }
              collection.toggleFavorite(auth.currentUser!.id, artwork.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isFav ? 'Removed from Favorites' : 'Added to Favorites'),
                  duration: const Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _openShareSheet(artwork.title, artwork.id),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Image viewport
                  GestureDetector(
                    onTap: () => _openZoomViewer(artwork.imageUrl),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.45,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.05),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Hero(
                              tag: 'artwork_${artwork.id}',
                              child: CachedNetworkImage(
                                imageUrl: artwork.imageUrl,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          // Visual pinch zoom hint
                          Positioned(
                            bottom: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.zoom_in, color: Colors.white, size: 14),
                                  SizedBox(width: 4),
                                  Text(
                                    'Tap to Zoom',
                                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),

                  // Detail Body
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title / Price / Buy section
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    artwork.title,
                                    style: theme.textTheme.headlineMedium?.copyWith(
                                      fontFamily: 'Playfair Display',
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    artwork.category,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  artwork.isForSale
                                      ? '\$${artwork.price.toStringAsFixed(2)}'
                                      : loc.translate('display_only'),
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: artwork.isForSale ? theme.colorScheme.primary : null,
                                  ),
                                ),
                                if (artwork.isForSale) ...[
                                  const SizedBox(height: 8),
                                  ElevatedButton(
                                    onPressed: () =>
                                        _openCheckoutSheet(artwork.title, artwork.price, artwork.artistId),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    ),
                                    child: Text(loc.translate('checkout')),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Artist profile header and follow button
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ArtistPortfolioScreen(artistId: artwork.artistId),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: theme.cardTheme.color,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.dividerColor,
                                width: 0.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundImage: NetworkImage(artistProfile.profilePictureUrl),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        artistProfile.name,
                                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${artistProfile.followersCount} ${loc.translate('followers')}',
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                if (auth.currentUser?.id != artwork.artistId)
                                  ElevatedButton(
                                    onPressed: () {
                                      if (!auth.isLoggedIn) {
                                        _showLoginRequiredAlert();
                                        return;
                                      }
                                      auth.toggleFollow(artwork.artistId);
                                      // Notify artist if followed
                                      if (!isFollowing) {
                                        Provider.of<NotificationProvider>(context, listen: false).addNotification(
                                          userId: artwork.artistId,
                                          title: 'New Follower',
                                          message: '${auth.currentUser!.name} started following your portfolio.',
                                          type: 'follow',
                                        );
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isFollowing ? theme.cardTheme.color : theme.colorScheme.primary,
                                      foregroundColor: isFollowing
                                          ? theme.textTheme.bodyLarge?.color
                                          : (theme.brightness == Brightness.dark ? Colors.black : Colors.white),
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      side: isFollowing ? BorderSide(color: theme.dividerColor) : null,
                                    ),
                                    child: Text(loc.translate(isFollowing ? 'following' : 'follow')),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Stats counters (Views, Likes, Comments)
                        Row(
                          children: [
                            Icon(Icons.remove_red_eye_outlined, size: 20, color: Colors.grey[600]),
                            const SizedBox(width: 6),
                            Text('${artwork.viewsCount} ${loc.translate('views')}'),
                            const Spacer(),
                            PulseLikeButton(
                              isLiked: isLiked,
                              count: artwork.likesCount,
                              onToggle: () {
                                gallery.toggleLike(artwork.id);
                                // Trigger alert
                                if (!isLiked && auth.isLoggedIn && artwork.artistId != auth.currentUser!.id) {
                                  Provider.of<NotificationProvider>(context, listen: false).addNotification(
                                    userId: artwork.artistId,
                                    title: 'Artwork Liked',
                                    message: '${auth.currentUser!.name} liked your artwork "${artwork.title}"',
                                    type: 'like',
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                        const Divider(height: 32),

                        // Description
                        Text(
                          artwork.description,
                          style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                        ),
                        const SizedBox(height: 16),

                        // Tags Row
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: artwork.tags.map((tag) {
                            return Chip(
                              label: Text('#$tag'),
                              labelStyle: const TextStyle(fontSize: 12),
                              padding: EdgeInsets.zero,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            );
                          }).toList(),
                        ),
                        const Divider(height: 48),

                        // Comments Section
                        Text(
                          loc.translate('comments'),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontFamily: 'Playfair Display',
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // List of comments
                        comments.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.symmetric(vertical: 24.0),
                                child: Center(
                                  child: Text('No comments yet. Be the first to share your thoughts!',
                                      style: TextStyle(color: Colors.grey, fontSize: 13)),
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: comments.length,
                                itemBuilder: (context, index) {
                                  final comment = comments[index];
                                  return _buildCommentTile(comment, artwork.artistId);
                                },
                              ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Top level Comment bar at bottom
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                border: Border(top: BorderSide(color: theme.dividerColor, width: 0.5)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: _replyingToCommentId == null 
                            ? loc.translate('add_comment')
                            : loc.translate('write_reply'),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.send, color: theme.colorScheme.primary),
                    onPressed: () {
                      if (_replyingToCommentId == null) {
                        _postComment();
                      } else {
                        _postReply(_replyingToCommentId!);
                      }
                    },
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCommentTile(CommentModel comment, String artistId) {
    final theme = Theme.of(context);
    final loc = Provider.of<LocaleProvider>(context);
    final isArtistAuthor = comment.userId == artistId;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(comment.userProfilePicture),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          comment.userName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (isArtistAuthor) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: theme.colorScheme.primary, width: 0.5),
                            ),
                            child: Text(
                              loc.translate('artist').split(' ')[0].toUpperCase(),
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      comment.content,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.brightness == Brightness.dark ? Colors.grey[200] : Colors.grey[800],
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _replyingToCommentId = comment.id;
                        });
                        // Focus on bottom bar textfield
                        FocusScope.of(context).nextFocus();
                      },
                      child: Text(
                        loc.translate('reply'),
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Nested replies
          if (comment.replies.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 36.0, top: 8.0),
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: comment.replies.length,
                itemBuilder: (context, rIdx) {
                  final reply = comment.replies[rIdx];
                  final isReplyArtist = reply.userId == artistId;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundImage: NetworkImage(reply.userProfilePicture),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    reply.userName,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (isReplyArtist) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: theme.colorScheme.primary, width: 0.5),
                                      ),
                                      child: Text(
                                        loc.translate('artist').split(' ')[0].toUpperCase(),
                                        style: TextStyle(
                                          color: theme.colorScheme.primary,
                                          fontSize: 7,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                reply.content,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 13,
                                  color: theme.brightness == Brightness.dark ? Colors.grey[300] : Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
