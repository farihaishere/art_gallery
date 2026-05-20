import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/collection_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/gallery_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/collection_provider.dart';
import '../../widgets/widgets.dart';
import '../feed/artwork_detail_screen.dart';

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key});

  void _showCreateCollectionDialog(BuildContext context) {
    final theme = Theme.of(context);
    final loc = Provider.of<LocaleProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final collection = Provider.of<CollectionProvider>(context, listen: false);

    final titleController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('New Collection'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Collection Name (e.g. Abstract Art)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isNotEmpty && auth.isLoggedIn) {
                  collection.createCollection(
                    auth.currentUser!.id,
                    titleController.text.trim(),
                    descController.text.trim(),
                  );
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Collection folder created!'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = Provider.of<LocaleProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final collection = Provider.of<CollectionProvider>(context);

    final user = auth.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(loc.translate('collections'))),
        body: const Center(
          child: Text('Please log in to manage your collections.'),
        ),
      );
    }

    final userCollections = collection.getUserCollections(user.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('collections')),
      ),
      body: userCollections.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: userCollections.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
              ),
              itemBuilder: (context, index) {
                final coll = userCollections[index];
                return _buildFolderCard(context, coll);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateCollectionDialog(context),
        icon: const Icon(Icons.create_new_folder),
        label: const Text('New Folder'),
      ),
    );
  }

  Widget _buildFolderCard(BuildContext context, CollectionModel collection) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CollectionItemsScreen(collectionId: collection.id),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor, width: 0.8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  collection.name.toLowerCase() == 'favorites'
                      ? Icons.favorite
                      : Icons.folder,
                  color: collection.name.toLowerCase() == 'favorites'
                      ? Colors.red
                      : theme.colorScheme.primary,
                  size: 32,
                ),
                // Exclude deleting the default Favorites folder
                if (collection.name.toLowerCase() != 'favorites')
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, size: 18),
                    onSelected: (val) {
                      if (val == 'delete') {
                        Provider.of<CollectionProvider>(context, listen: false)
                            .deleteCollection(collection.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Collection deleted.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete Folder', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
              ],
            ),
            const Spacer(),
            Text(
              collection.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${collection.artworkIds.length} items',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Sub-screen listing artwork entries in a specific folder
class CollectionItemsScreen extends StatelessWidget {
  final String collectionId;

  const CollectionItemsScreen({super.key, required this.collectionId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final collection = Provider.of<CollectionProvider>(context);
    final gallery = Provider.of<GalleryProvider>(context);

    final coll = collection.collections.firstWhere(
      (c) => c.id == collectionId,
      orElse: () => CollectionModel(
        id: '',
        userId: '',
        name: 'Unknown',
        artworkIds: [],
        createdAt: DateTime.now(),
      ),
    );

    if (coll.id.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Collection not found')),
      );
    }

    // Resolve saved artwork IDs to full models
    final savedArtworks = gallery.artworks.where((art) => coll.artworkIds.contains(art.id)).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(coll.name),
      ),
      body: savedArtworks.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.folder_open, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No items in this collection.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: savedArtworks.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.8,
              ),
              itemBuilder: (context, index) {
                final art = savedArtworks[index];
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
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.white, size: 20),
                      onPressed: () {
                        collection.toggleArtworkInCollection(collectionId, art.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Removed item from collection.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
