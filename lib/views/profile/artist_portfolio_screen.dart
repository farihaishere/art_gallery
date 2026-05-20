import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/gallery_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/widgets.dart';
import '../feed/artwork_detail_screen.dart';

class ArtistPortfolioScreen extends StatelessWidget {
  final String artistId;

  const ArtistPortfolioScreen({super.key, required this.artistId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = Provider.of<LocaleProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final gallery = Provider.of<GalleryProvider>(context);

    final artist = auth.getArtistProfile(artistId);
    if (artist == null) {
      return const Scaffold(
        body: Center(child: Text('Artist not found')),
      );
    }

    final isFollowing = auth.isFollowing(artistId);
    // Artworks by this artist
    final artworks = gallery.artworks.where((art) => art.artistId == artistId).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(artist.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 550),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header details
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: NetworkImage(artist.profilePictureUrl),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        artist.name,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontFamily: 'Playfair Display',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'DIGITAL ARTIST',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Social Links Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (artist.instagramLink.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.camera_alt),
                        tooltip: 'Instagram',
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Simulated opening: ${artist.instagramLink}'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                    if (artist.twitterLink.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.close), // X icon
                        tooltip: 'X (Twitter)',
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Simulated opening: ${artist.twitterLink}'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                // Artist Bio Card
                if (artist.bio.isNotEmpty) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        artist.bio,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Stats row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStat(context, count: artist.followersCount, label: loc.translate('followers')),
                    _buildStat(context, count: artworks.length, label: 'Artworks'),
                  ],
                ),
                const SizedBox(height: 24),

                // Follow / Unfollow Button
                if (auth.currentUser?.id != artistId)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48.0),
                    child: ElevatedButton(
                      onPressed: () {
                        if (!auth.isLoggedIn) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please log in to follow artists.'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }
                        auth.toggleFollow(artistId);
                        if (!isFollowing) {
                          Provider.of<NotificationProvider>(context, listen: false).addNotification(
                            userId: artistId,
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
                        side: isFollowing ? BorderSide(color: theme.dividerColor) : null,
                      ),
                      child: Text(loc.translate(isFollowing ? 'following' : 'follow')),
                    ),
                  ),
                const Divider(height: 48),

                // Portfolio grid
                Text(
                  'Portfolio Gallery',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontFamily: 'Playfair Display',
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 16),

                artworks.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 36.0),
                          child: Text(
                            'No artwork uploads found from this artist.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: artworks.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.8,
                        ),
                        itemBuilder: (context, index) {
                          final art = artworks[index];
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
                          );
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStat(BuildContext context, {required int count, required String label}) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          '$count',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}
