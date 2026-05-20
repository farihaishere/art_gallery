import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/auth_provider.dart';
import '../../providers/gallery_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/widgets.dart';
import 'artwork_detail_screen.dart';

class HomeFeedScreen extends StatelessWidget {
  const HomeFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = Provider.of<LocaleProvider>(context);
    final gallery = Provider.of<GalleryProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final isDark = theme.brightness == Brightness.dark;

    final categories = ['All', 'Abstract', '3D Render', 'Digital Painting', 'Pixel Art', 'Photography'];

    // Determine grid columns based on screen width
    final double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = 2;
    if (screenWidth >= 1000) {
      crossAxisCount = 4;
    } else if (screenWidth >= 600) {
      crossAxisCount = 3;
    }

    final artworks = gallery.filteredArtworks;
    final trendingArtworks = gallery.artworks.take(3).toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Elegant Header Bar
          SliverAppBar(
            floating: true,
            expandedHeight: 80.0,
            backgroundColor: theme.scaffoldBackgroundColor,
            title: Row(
              children: [
                Icon(Icons.blur_on, color: theme.colorScheme.primary, size: 30),
                const SizedBox(width: 8),
                Text(
                  loc.translate('app_title'),
                  style: const TextStyle(
                    fontFamily: 'Playfair Display',
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
            actions: [
              if (auth.isLoggedIn)
                Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundImage: NetworkImage(auth.currentUser!.profilePictureUrl),
                  ),
                ),
            ],
          ),

          // Horizontal Trending Carousel (Hidden if filter is active)
          if (gallery.selectedCategory == 'All' && gallery.searchQuery.isEmpty && trendingArtworks.isNotEmpty)
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Text(
                      loc.translate('trending'),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontFamily: 'Playfair Display',
                        fontSize: 22,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: trendingArtworks.length,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemBuilder: (context, index) {
                        final art = trendingArtworks[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ArtworkDetailScreen(artworkId: art.id),
                              ),
                            );
                          },
                          child: Container(
                            width: screenWidth > 600 ? 400 : 300,
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: CachedNetworkImage(
                                      imageUrl: art.imageUrl,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  // Dark elegant vignette overlay
                                  Positioned.fill(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.black.withOpacity(0.85),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 16,
                                    left: 16,
                                    right: 16,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          art.title,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'by ${art.artistName}',
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(0.7),
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),

          // Filters and Sorting header
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.translate('latest'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontFamily: 'Playfair Display',
                          fontSize: 20,
                        ),
                      ),
                      // Sorting Dropdown
                      DropdownButton<String>(
                        value: gallery.selectedSort,
                        icon: const Icon(Icons.sort, size: 18),
                        underline: const SizedBox(),
                        onChanged: (val) {
                          if (val != null) gallery.setSort(val);
                        },
                        items: [
                          DropdownMenuItem(value: 'Newest', child: Text(loc.translate('latest').split(' ')[1])),
                          DropdownMenuItem(value: 'Likes', child: Text(loc.translate('popular'))),
                          DropdownMenuItem(value: 'Views', child: Text(loc.translate('views'))),
                        ],
                      ),
                    ],
                  ),
                ),
                // Category Chip Row
                SizedBox(
                  height: 60,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final isSelected = gallery.selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: ChoiceChip(
                          label: Text(cat == 'All' ? loc.translate('all') : cat),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) gallery.setCategory(cat);
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          backgroundColor: isDark ? const Color(0xFF1E1E22) : const Color(0xFFE2E2EC),
                          selectedColor: theme.colorScheme.primary.withOpacity(0.2),
                          side: BorderSide(
                            color: isSelected ? theme.colorScheme.primary : Colors.transparent,
                            width: 1,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),

          // Main Grid list
          artworks.isEmpty
              ? SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.image_search, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(loc.translate('no_art_found')),
                      ],
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.8,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final art = artworks[index];
                        final isLiked = gallery.isLiked(art.id);
                        return ArtworkGridCard(
                          artwork: art,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ArtworkDetailScreen(artworkId: art.id),
                              ),
                            );
                          },
                          trailing: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: Icon(
                                isLiked ? Icons.favorite : Icons.favorite_border,
                                color: isLiked ? Colors.red : Colors.white,
                                size: 20,
                              ),
                              onPressed: () {
                                gallery.toggleLike(art.id);
                                // Trigger notification update if not self
                                if (auth.isLoggedIn && art.artistId != auth.currentUser!.id) {
                                  final notifProv = Provider.of<NotificationProvider>(context, listen: false);
                                  notifProv.addNotification(
                                    userId: art.artistId,
                                    title: 'Artwork Liked',
                                    message: '${auth.currentUser!.name} liked your artwork "${art.title}"',
                                    type: 'like',
                                  );
                                }
                              },
                            ),
                          ),
                        );
                      },
                      childCount: artworks.length,
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
