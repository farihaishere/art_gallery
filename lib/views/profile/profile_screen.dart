import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/gallery_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/widgets.dart';
import '../auth/login_screen.dart';
import '../feed/artwork_detail_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final _instaController = TextEditingController();
  final _twitterController = TextEditingController();
  final _picController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _instaController.dispose();
    _twitterController.dispose();
    _picController.dispose();
    super.dispose();
  }

  void _initFields(auth) {
    final user = auth.currentUser;
    if (user != null) {
      _nameController.text = user.name;
      _bioController.text = user.bio;
      _instaController.text = user.instagramLink;
      _twitterController.text = user.twitterLink;
      _picController.text = user.profilePictureUrl;
    }
  }

  void _saveProfile() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await auth.updateProfile(
      name: _nameController.text.trim(),
      bio: _bioController.text.trim(),
      profilePictureUrl: _picController.text.trim(),
      instagramLink: _instaController.text.trim(),
      twitterLink: _twitterController.text.trim(),
    );
    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully!'), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = Provider.of<LocaleProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final themeProv = Provider.of<ThemeProvider>(context);
    final gallery = Provider.of<GalleryProvider>(context);

    final user = auth.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Not logged in')),
      );
    }

    final isArtist = user.role == 'Artist';
    // Filter artworks uploaded by this artist
    final myArtworks = gallery.artworks.where((art) => art.artistId == user.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('profile')),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit_outlined),
            onPressed: () {
              if (!_isEditing) {
                _initFields(auth);
              }
              setState(() => _isEditing = !_isEditing);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () {
              auth.logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 550),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Avatar, Name, Role info
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: NetworkImage(user.profilePictureUrl),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user.name,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontFamily: 'Playfair Display',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.role == 'Artist' ? 'PRO ARTIST' : 'COLLECTOR',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Edit fields (if editing is active)
                if (_isEditing) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Edit Profile', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(labelText: 'Name'),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _picController,
                            decoration: const InputDecoration(labelText: 'Profile Picture URL'),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _bioController,
                            maxLines: 3,
                            decoration: const InputDecoration(labelText: 'Bio'),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _instaController,
                            decoration: const InputDecoration(labelText: 'Instagram Link'),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _twitterController,
                            decoration: const InputDecoration(labelText: 'X/Twitter Link'),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: _saveProfile,
                            child: Text(loc.translate('save')),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ] else ...[
                  // Bio description card
                  if (user.bio.isNotEmpty) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          user.bio,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Stats Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatColumn(context, count: user.followersCount, label: loc.translate('followers')),
                      _buildStatColumn(context, count: user.followingCount, label: loc.translate('following')),
                      if (isArtist)
                        _buildStatColumn(context, count: myArtworks.length, label: 'Uploads'),
                    ],
                  ),
                  const Divider(height: 40),

                  // Language & Dark/Light mode controls inside Profile settings card
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.palette_outlined),
                          title: const Text('Dark Mode'),
                          trailing: Switch(
                            value: themeProv.isDarkMode,
                            activeColor: theme.colorScheme.primary,
                            onChanged: (_) {
                              themeProv.toggleTheme();
                            },
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.language_outlined),
                          title: Text(loc.translate('language')),
                          trailing: DropdownButton<String>(
                            value: loc.localeCode,
                            underline: const SizedBox(),
                            onChanged: (code) {
                              if (code != null) loc.setLocale(code);
                            },
                            items: const [
                              DropdownMenuItem(value: 'en', child: Text('English')),
                              DropdownMenuItem(value: 'es', child: Text('Español')),
                              DropdownMenuItem(value: 'fr', child: Text('Français')),
                              DropdownMenuItem(value: 'ja', child: Text('日本語')),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 40),

                  // Portfolio list if user is an artist
                  if (isArtist) ...[
                    Text(
                      'My Portfolio Gallery',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontFamily: 'Playfair Display',
                      ),
                    ),
                    const SizedBox(height: 12),
                    myArtworks.isEmpty
                        ? const Center(child: Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Text('No artworks uploaded yet.', style: TextStyle(color: Colors.grey)),
                          ))
                        : GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: myArtworks.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.8,
                            ),
                            itemBuilder: (context, index) {
                              final art = myArtworks[index];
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
                  ]
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatColumn(BuildContext context, {required int count, required String label}) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          '$count',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}
