import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/gallery_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/widgets.dart';
import 'artwork_detail_screen.dart';

class SearchExploreScreen extends StatefulWidget {
  const SearchExploreScreen({super.key});

  @override
  State<SearchExploreScreen> createState() => _SearchExploreScreenState();
}

class _SearchExploreScreenState extends State<SearchExploreScreen> with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  bool _showSuggestions = false;
  late AnimationController _wandController;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _focusNode.addListener(_onFocusChanged);
    
    _wandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _wandController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text;
    Provider.of<GalleryProvider>(context, listen: false).setSearchQuery(query);
    setState(() {
      _showSuggestions = query.isNotEmpty && _focusNode.hasFocus;
    });
  }

  void _onFocusChanged() {
    setState(() {
      _showSuggestions = _searchController.text.isNotEmpty && _focusNode.hasFocus;
    });
  }

  void _selectSuggestion(String suggestion) {
    // Remove starting '#' for tags to query cleanly
    final cleanSuggestion = suggestion.startsWith('#') 
        ? suggestion.substring(1) 
        : suggestion;
        
    _searchController.text = cleanSuggestion;
    Provider.of<GalleryProvider>(context, listen: false).setSearchQuery(cleanSuggestion);
    _focusNode.unfocus();
    setState(() {
      _showSuggestions = false;
    });
  }

  void _triggerRandomArtwork() {
    final gallery = Provider.of<GalleryProvider>(context, listen: false);
    if (gallery.artworks.isEmpty) return;
    
    final randomIdx = Random().nextInt(gallery.artworks.length);
    final selectedArt = gallery.artworks[randomIdx];

    // Show a beautiful custom transient snackbar before navigating
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.auto_awesome, color: Colors.amber),
            const SizedBox(width: 8),
            Text('Entering: "${selectedArt.title}"'),
          ],
        ),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ArtworkDetailScreen(artworkId: selectedArt.id),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = Provider.of<LocaleProvider>(context);
    final gallery = Provider.of<GalleryProvider>(context);
    final isDark = theme.brightness == Brightness.dark;

    final suggestions = gallery.getSearchSuggestions(_searchController.text);
    final artworks = gallery.filteredArtworks;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('explore')),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                gallery.setSearchQuery('');
              },
            ),
        ],
      ),
      body: Stack(
        children: [
          // Screen content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                // Search Field
                Hero(
                  tag: 'search_bar',
                  child: Material(
                    color: Colors.transparent,
                    child: TextField(
                      controller: _searchController,
                      focusNode: _focusNode,
                      decoration: InputDecoration(
                        hintText: loc.translate('search_placeholder'),
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Main body area (if typing show grid, else show Curated Explore categories)
                Expanded(
                  child: _searchController.text.trim().isNotEmpty
                      ? artworks.isEmpty
                          ? Center(
                              child: Text(loc.translate('no_art_found')),
                            )
                          : GridView.builder(
                              itemCount: artworks.length,
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: MediaQuery.of(context).size.width >= 720 ? 3 : 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.85,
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
                            )
                      : SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Curated Header
                              Text(
                                'Curated Collections',
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontFamily: 'Playfair Display',
                                  fontSize: 20,
                                ),
                              ),
                              const SizedBox(height: 16),
                              
                              // Categories Cards grid
                              _buildCuratedCard(
                                context,
                                title: 'Obsidian Abstract',
                                desc: 'Generative fluid designs with high contrast overlays.',
                                image: 'https://images.unsplash.com/photo-1541701494587-cb58502866ab?w=400',
                                category: 'Abstract',
                              ),
                              const SizedBox(height: 12),
                              _buildCuratedCard(
                                context,
                                title: 'Hyperreal 3D Spheres',
                                desc: 'Refraction modeling, lighting renders, and chrome.',
                                image: 'https://images.unsplash.com/photo-1634017839464-5c339ebe3cb4?w=400',
                                category: '3D Render',
                              ),
                              const SizedBox(height: 12),
                              _buildCuratedCard(
                                context,
                                title: 'Futuristic Pixel Art',
                                desc: 'Nostalgic 16-bit cyber cities and dome outposts.',
                                image: 'https://images.unsplash.com/photo-1607604276583-eef5d076aa5f?w=400',
                                category: 'Pixel Art',
                              ),
                              const SizedBox(height: 60), // Space for FAB
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),

          // Autocomplete Dropdown overlay
          if (_showSuggestions && suggestions.isNotEmpty)
            Positioned(
              top: 76,
              left: 16,
              right: 16,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(16),
                color: isDark ? const Color(0xFF1E1E24) : Colors.white,
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: suggestions.length,
                  itemBuilder: (context, index) {
                    final sug = suggestions[index];
                    return ListTile(
                      leading: Icon(
                        sug.startsWith('#') ? Icons.tag : Icons.north_west,
                        size: 16,
                      ),
                      title: Text(sug),
                      onTap: () => _selectSuggestion(sug),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
      
      // Magic Wand Random Artwork Floating Action Button
      floatingActionButton: AnimatedBuilder(
        animation: _wandController,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, -5 * _wandController.value),
            child: FloatingActionButton.extended(
              onPressed: _triggerRandomArtwork,
              icon: const Icon(Icons.auto_awesome),
              label: Text(loc.translate('random_art')),
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: isDark ? Colors.black : Colors.white,
            ),
          );
        },
      ),
    );
  }

  Widget _buildCuratedCard(
    BuildContext context, {
    required String title,
    required String desc,
    required String image,
    required String category,
  }) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () {
        final gallery = Provider.of<GalleryProvider>(context, listen: false);
        gallery.setCategory(category);
        gallery.setSearchQuery('');
        // Toggle view tab by simulating feedback (or showing matching alert)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Switched category filter to: $category'),
            duration: const Duration(seconds: 1),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 120,
          child: Stack(
            children: [
              Positioned.fill(
                child: CachedNetworkImage(
                  imageUrl: image,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.transparent,
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      desc,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 11,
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
  }
}
