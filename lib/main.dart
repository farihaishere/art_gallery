import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Services
import 'services/storage_service.dart';

// Providers
import 'providers/theme_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/gallery_provider.dart';
import 'providers/collection_provider.dart';
import 'providers/notification_provider.dart';

// Theme
import 'utils/theme.dart';

// Views
import 'views/auth/login_screen.dart';
import 'views/navigation_hub.dart';

void main() async {
  // Ensure Flutter engine integrations are initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize SharedPreferences-backed Storage Service
  await StorageService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => GalleryProvider()),
        ChangeNotifierProvider(create: (_) => CollectionProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return MaterialApp(
      title: 'Aether Gallery',
      debugShowCheckedModeBanner: false,
      
      // Theme settings
      themeMode: themeProvider.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      
      // Locale settings
      locale: localeProvider.locale,
      
      // Auto routing based on login session status
      home: authProvider.isLoggedIn ? const NavigationHub() : const LoginScreen(),
    );
  }
}
