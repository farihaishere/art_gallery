import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/notification_provider.dart';
import '../widgets/widgets.dart';

// Import views
import 'feed/home_feed_screen.dart';
import 'feed/search_explore_screen.dart';
import 'upload/upload_artwork_screen.dart';
import 'collections/collections_screen.dart';
import 'notifications/notifications_screen.dart';
import 'profile/profile_screen.dart';

class NavigationHub extends StatefulWidget {
  const NavigationHub({super.key});

  @override
  State<NavigationHub> createState() => _NavigationHubState();
}

class _NavigationHubState extends State<NavigationHub> {
  int _selectedIndex = 0;

  // Cache screens to preserve state
  List<Widget> _getScreens(bool isArtist) {
    return [
      const HomeFeedScreen(),
      const SearchExploreScreen(),
      if (isArtist) const UploadArtworkScreen(),
      const CollectionsScreen(),
      const NotificationsScreen(),
      const ProfileScreen(),
    ];
  }

  List<NavigationDestination> _getDestinations(BuildContext context, bool isArtist) {
    final loc = Provider.of<LocaleProvider>(context);
    final unread = Provider.of<NotificationProvider>(context).getUnreadCount(
      Provider.of<AuthProvider>(context, listen: false).currentUser?.id ?? '',
    );

    return [
      NavigationDestination(
        icon: const Icon(Icons.home_outlined),
        selectedIcon: const Icon(Icons.home),
        label: loc.translate('trending').split(' ')[0],
      ),
      NavigationDestination(
        icon: const Icon(Icons.search_outlined),
        selectedIcon: const Icon(Icons.search),
        label: loc.translate('explore'),
      ),
      if (isArtist)
        NavigationDestination(
          icon: const Icon(Icons.add_circle_outline),
          selectedIcon: const Icon(Icons.add_circle),
          label: loc.translate('upload_art').split(' ')[0],
        ),
      NavigationDestination(
        icon: const Icon(Icons.folder_open_outlined),
        selectedIcon: const Icon(Icons.folder),
        label: loc.translate('collections').split(' ')[0],
      ),
      NavigationDestination(
        icon: Badge.count(
          count: unread,
          isLabelVisible: unread > 0,
          child: const Icon(Icons.notifications_outlined),
        ),
        selectedIcon: Badge.count(
          count: unread,
          isLabelVisible: unread > 0,
          child: const Icon(Icons.notifications),
        ),
        label: loc.translate('notifications'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.person_outline),
        selectedIcon: const Icon(Icons.person),
        label: loc.translate('profile').split(' ')[0],
      ),
    ];
  }

  List<NavigationRailDestination> _getRailDestinations(BuildContext context, bool isArtist) {
    final loc = Provider.of<LocaleProvider>(context);
    final unread = Provider.of<NotificationProvider>(context).getUnreadCount(
      Provider.of<AuthProvider>(context, listen: false).currentUser?.id ?? '',
    );

    return [
      NavigationRailDestination(
        icon: const Icon(Icons.home_outlined),
        selectedIcon: const Icon(Icons.home),
        label: Text(loc.translate('trending').split(' ')[0]),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.search_outlined),
        selectedIcon: const Icon(Icons.search),
        label: Text(loc.translate('explore')),
      ),
      if (isArtist)
        NavigationRailDestination(
          icon: const Icon(Icons.add_circle_outline),
          selectedIcon: const Icon(Icons.add_circle),
          label: Text(loc.translate('upload_art').split(' ')[0]),
        ),
      NavigationRailDestination(
        icon: const Icon(Icons.folder_open_outlined),
        selectedIcon: const Icon(Icons.folder),
        label: Text(loc.translate('collections').split(' ')[0]),
      ),
      NavigationRailDestination(
        icon: Badge.count(
          count: unread,
          isLabelVisible: unread > 0,
          child: const Icon(Icons.notifications_outlined),
        ),
        selectedIcon: Badge.count(
          count: unread,
          isLabelVisible: unread > 0,
          child: const Icon(Icons.notifications),
        ),
        label: Text(loc.translate('notifications')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.person_outline),
        selectedIcon: const Icon(Icons.person),
        label: Text(loc.translate('profile').split(' ')[0]),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final notifProv = Provider.of<NotificationProvider>(context);
    final isArtist = auth.isArtist;

    final screens = _getScreens(isArtist);
    // Boundary check in case role swap changes screens length
    if (_selectedIndex >= screens.length) {
      _selectedIndex = 0;
    }

    final double width = MediaQuery.of(context).size.width;
    final bool isTablet = width >= 720;

    return Scaffold(
      body: Stack(
        children: [
          // Content Layout
          isTablet
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (index) {
                        setState(() => _selectedIndex = index);
                      },
                      labelType: NavigationRailLabelType.all,
                      destinations: _getRailDestinations(context, isArtist),
                      backgroundColor: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF0C0C0E)
                          : const Color(0xFFF0F0F5),
                      selectedIconTheme: IconThemeData(color: Theme.of(context).colorScheme.primary),
                      unselectedIconTheme: const IconThemeData(color: Colors.grey),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: IndexedStack(
                        index: _selectedIndex,
                        children: screens,
                      ),
                    ),
                  ],
                )
              : IndexedStack(
                  index: _selectedIndex,
                  children: screens,
                ),

          // Sliding Transient Notification banner Overlay
          if (notifProv.latestTransientAlert != null)
            NotificationBanner(
              title: notifProv.latestTransientAlert!.title,
              message: notifProv.latestTransientAlert!.message,
              type: notifProv.latestTransientAlert!.type,
              onDismiss: () {
                notifProv.clearTransientAlert();
              },
            ),
        ],
      ),
      bottomNavigationBar: isTablet
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              destinations: _getDestinations(context, isArtist),
            ),
    );
  }
}
