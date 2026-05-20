import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../navigation_hub.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _bioController = TextEditingController();

  String _selectedRole = 'Enthusiast';
  String _selectedAvatarUrl = '';
  String? _errorMessage;

  // Curated premium preset avatars
  final List<String> _presetAvatars = [
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150', // Female neon portrait
    'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=150', // Male portrait
    'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=150', // Cool female
    'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=150', // Refined male
    'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=150', // Vibrant female
  ];

  @override
  void initState() {
    super.initState();
    // Default to the first avatar
    _selectedAvatarUrl = _presetAvatars[0];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _errorMessage = null);

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final success = await auth.register(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text.trim(),
      _selectedRole,
      bio: _bioController.text.trim(),
      profilePictureUrl: _selectedAvatarUrl,
    );

    if (mounted) {
      if (success) {
        // Clear stack and navigate to NavHub
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const NavigationHub()),
          (route) => false,
        );
      } else {
        setState(() {
          final loc = Provider.of<LocaleProvider>(context, listen: false);
          _errorMessage = loc.localeCode == 'en'
              ? 'This email address is already registered.'
              : 'Esta dirección de correo electrónico ya está registrada.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = Provider.of<LocaleProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('signup')),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Avatar selector title
                    Text(
                      'Choose your avatar:',
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    // Horizontal avatar list
                    SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        itemCount: _presetAvatars.length,
                        itemBuilder: (context, index) {
                          final avatar = _presetAvatars[index];
                          final isSelected = _selectedAvatarUrl == avatar;
                          return GestureDetector(
                            onTap: () {
                              setState(() => _selectedAvatarUrl = avatar);
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? theme.colorScheme.primary : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 30,
                                backgroundImage: NetworkImage(avatar),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 28),
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: theme.colorScheme.error.withOpacity(0.3)),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: theme.colorScheme.error, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    // Full Name
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: loc.translate('name'),
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Email
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: loc.translate('email'),
                        prefixIcon: const Icon(Icons.email_outlined),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter email';
                        }
                        if (!val.contains('@')) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Password
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: loc.translate('password'),
                        prefixIcon: const Icon(Icons.lock_outline),
                      ),
                      validator: (val) {
                        if (val == null || val.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Role Segmented Selector
                    Text(
                      loc.translate('role'),
                      style: theme.textTheme.titleMedium?.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E1E22) : const Color(0xFFE2E2EC),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: Center(child: Text(loc.translate('enthusiast').split(' ')[0])),
                              selected: _selectedRole == 'Enthusiast',
                              onSelected: (selected) {
                                if (selected) setState(() => _selectedRole = 'Enthusiast');
                              },
                              backgroundColor: Colors.transparent,
                              selectedColor: theme.colorScheme.primary.withOpacity(0.2),
                              side: BorderSide.none,
                            ),
                          ),
                          Expanded(
                            child: ChoiceChip(
                              label: Center(child: Text(loc.translate('artist').split(' ')[0])),
                              selected: _selectedRole == 'Artist',
                              onSelected: (selected) {
                                if (selected) setState(() => _selectedRole = 'Artist');
                              },
                              backgroundColor: Colors.transparent,
                              selectedColor: theme.colorScheme.primary.withOpacity(0.2),
                              side: BorderSide.none,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Bio
                    TextFormField(
                      controller: _bioController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: loc.translate('bio'),
                        prefixIcon: const Icon(Icons.description_outlined),
                      ),
                    ),
                    const SizedBox(height: 28),
                    // Submit button
                    auth.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(
                            onPressed: _submit,
                            child: Text(loc.translate('signup')),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
