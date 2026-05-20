import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/gallery_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/notification_provider.dart';

class UploadArtworkScreen extends StatefulWidget {
  const UploadArtworkScreen({super.key});

  @override
  State<UploadArtworkScreen> createState() => _UploadArtworkScreenState();
}

class _UploadArtworkScreenState extends State<UploadArtworkScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _tagsController = TextEditingController();
  final _priceController = TextEditingController();
  final _customUrlController = TextEditingController();

  String _selectedCategory = 'Abstract';
  bool _isForSale = false;
  String _selectedImageUrl = '';
  bool _isUploading = false;
  double _uploadProgress = 0.0;

  // High-res curated templates for quick uploading
  final List<Map<String, String>> _artworkPresets = [
    {
      'name': 'Fluid Splash',
      'url': 'https://images.unsplash.com/photo-1549887534-1541e9326642?w=800',
    },
    {
      'name': 'Stellar Rift',
      'url': 'https://images.unsplash.com/photo-1515405295579-ba7b45403062?w=800',
    },
    {
      'name': 'Modern Pavilion',
      'url': 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=800',
    },
    {
      'name': 'Neon Eclipse',
      'url': 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=800',
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedImageUrl = _artworkPresets[0]['url']!;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _tagsController.dispose();
    _priceController.dispose();
    _customUrlController.dispose();
    super.dispose();
  }

  void _submitUpload() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final gallery = Provider.of<GalleryProvider>(context, listen: false);

    if (!auth.isLoggedIn) return;

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });

    // Simulate progress updates
    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 120));
      if (mounted) {
        setState(() {
          _uploadProgress = i * 0.1;
        });
      }
    }

    final artist = auth.currentUser!;
    final tagsList = _tagsController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final imagePath = _customUrlController.text.trim().isNotEmpty
        ? _customUrlController.text.trim()
        : _selectedImageUrl;

    final priceVal = double.tryParse(_priceController.text) ?? 0.0;

    final success = await gallery.uploadArtwork(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      imageUrl: imagePath,
      artistId: artist.id,
      artistName: artist.name,
      artistProfilePicture: artist.profilePictureUrl,
      category: _selectedCategory,
      tags: tagsList.isEmpty ? ['Digital'] : tagsList,
      isForSale: _isForSale,
      price: _isForSale ? priceVal : 0.0,
    );

    if (mounted) {
      setState(() => _isUploading = false);
      if (success) {
        // Trigger simulated followers alert notification
        final notifProv = Provider.of<NotificationProvider>(context, listen: false);
        notifProv.addNotification(
          userId: artist.id,
          title: 'Artwork Uploaded',
          message: 'Your artwork "${_titleController.text}" has been successfully published to the gallery.',
          type: 'upload',
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎉 Artwork uploaded successfully!'),
            behavior: SnackBarBehavior.floating,
          ),
        );

        // Reset inputs
        _titleController.clear();
        _descController.clear();
        _tagsController.clear();
        _priceController.clear();
        _customUrlController.clear();
        setState(() {
          _isForSale = false;
          _selectedImageUrl = _artworkPresets[0]['url']!;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = Provider.of<LocaleProvider>(context);
    final isDark = theme.brightness == Brightness.dark;

    final categories = ['Abstract', '3D Render', 'Digital Painting', 'Pixel Art', 'Photography'];

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('upload_art')),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Select Artwork File:',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      // Presets selector
                      SizedBox(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _artworkPresets.length,
                          itemBuilder: (context, index) {
                            final preset = _artworkPresets[index];
                            final isSelected = _selectedImageUrl == preset['url'] && _customUrlController.text.isEmpty;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedImageUrl = preset['url']!;
                                  _customUrlController.clear();
                                });
                              },
                              child: Container(
                                width: 100,
                                margin: const EdgeInsets.only(right: 12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected ? theme.colorScheme.primary : Colors.transparent,
                                    width: 3,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(9),
                                  child: Image.network(
                                    preset['url']!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Custom image URL
                      TextFormField(
                        controller: _customUrlController,
                        onChanged: (val) {
                          setState(() {});
                        },
                        decoration: const InputDecoration(
                          labelText: 'Or enter custom image/GIF URL',
                          prefixIcon: Icon(Icons.link),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Artwork Title
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Artwork Title',
                          prefixIcon: Icon(Icons.title),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter a title';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      // Description
                      TextFormField(
                        controller: _descController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter description';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      // Category selection
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Category:', style: theme.textTheme.titleMedium),
                          DropdownButton<String>(
                            value: _selectedCategory,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedCategory = val);
                              }
                            },
                            items: categories.map((cat) {
                              return DropdownMenuItem(value: cat, child: Text(cat));
                            }).toList(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Tags (comma separated)
                      TextFormField(
                        controller: _tagsController,
                        decoration: const InputDecoration(
                          labelText: 'Tags (comma separated, e.g. digital, neon)',
                          prefixIcon: Icon(Icons.label_outline),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Sale settings
                      SwitchListTile(
                        title: Text(loc.translate('for_sale')),
                        subtitle: Text(_isForSale ? 'Enthusiasts can purchase this' : 'Display gallery feed only'),
                        value: _isForSale,
                        activeColor: theme.colorScheme.primary,
                        onChanged: (val) {
                          setState(() => _isForSale = val);
                        },
                      ),
                      if (_isForSale) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _priceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: loc.translate('price'),
                            prefixIcon: const Icon(Icons.attach_money),
                          ),
                          validator: (val) {
                            if (_isForSale) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Please specify price';
                              }
                              if (double.tryParse(val) == null) {
                                return 'Enter a valid number';
                              }
                            }
                            return null;
                          },
                        ),
                      ],
                      const SizedBox(height: 32),
                      // Submit button
                      ElevatedButton(
                        onPressed: _submitUpload,
                        child: Text(loc.translate('upload_art')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Uploading progress overlay
          if (_isUploading)
            Container(
              color: Colors.black.withOpacity(0.7),
              child: Center(
                child: Container(
                  width: 280,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E22) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Processing Artwork...',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: _uploadProgress,
                        color: theme.colorScheme.primary,
                        backgroundColor: theme.dividerColor,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${(_uploadProgress * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                ),
              ),
            )
        ],
      ),
    );
  }
}
