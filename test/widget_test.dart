import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:art_gallery/main.dart';
import 'package:art_gallery/services/storage_service.dart';
import 'package:art_gallery/providers/theme_provider.dart';
import 'package:art_gallery/providers/locale_provider.dart';
import 'package:art_gallery/providers/auth_provider.dart';
import 'package:art_gallery/providers/gallery_provider.dart';
import 'package:art_gallery/providers/collection_provider.dart';
import 'package:art_gallery/providers/notification_provider.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
  });

  testWidgets('Digital Art Gallery smoke test - Login screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(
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

    // Verify the login title shows up
    expect(find.text('Aether Gallery'), findsOneWidget);
    // Verify existence of username & password fields
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });
}
