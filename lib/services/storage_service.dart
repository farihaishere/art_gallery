import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/artwork_model.dart';
import '../models/comment_model.dart';
import '../models/collection_model.dart';
import '../models/notification_model.dart';
import 'mock_data.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _initDefaultData();
  }

  static void _initDefaultData() {
    // Populate default data if not already set
    if (!_prefs.containsKey('users')) {
      final usersJson = MockData.initialUsers.map((u) => jsonEncode(u.toJson())).toList();
      _prefs.setStringList('users', usersJson);
    }
    if (!_prefs.containsKey('artworks')) {
      final artworksJson = MockData.initialArtworks.map((a) => jsonEncode(a.toJson())).toList();
      _prefs.setStringList('artworks', artworksJson);
    }
    if (!_prefs.containsKey('comments')) {
      final commentsJson = MockData.initialComments.map((c) => jsonEncode(c.toJson())).toList();
      _prefs.setStringList('comments', commentsJson);
    }
    if (!_prefs.containsKey('notifications')) {
      final notifsJson = MockData.initialNotifications.map((n) => jsonEncode(n.toJson())).toList();
      _prefs.setStringList('notifications', notifsJson);
    }
    if (!_prefs.containsKey('collections')) {
      _prefs.setStringList('collections', []);
    }
  }

  // --- Users ---
  static List<UserModel> getUsers() {
    final list = _prefs.getStringList('users') ?? [];
    return list.map((item) => UserModel.fromJson(jsonDecode(item))).toList();
  }

  static void saveUsers(List<UserModel> users) {
    final list = users.map((u) => jsonEncode(u.toJson())).toList();
    _prefs.setStringList('users', list);
  }

  static void saveUser(UserModel user) {
    final users = getUsers();
    final index = users.indexWhere((u) => u.id == user.id);
    if (index >= 0) {
      users[index] = user;
    } else {
      users.add(user);
    }
    saveUsers(users);
  }

  // --- Artworks ---
  static List<ArtworkModel> getArtworks() {
    final list = _prefs.getStringList('artworks') ?? [];
    return list.map((item) => ArtworkModel.fromJson(jsonDecode(item))).toList();
  }

  static void saveArtworks(List<ArtworkModel> artworks) {
    final list = artworks.map((a) => jsonEncode(a.toJson())).toList();
    _prefs.setStringList('artworks', list);
  }

  static void saveArtwork(ArtworkModel artwork) {
    final artworks = getArtworks();
    final index = artworks.indexWhere((a) => a.id == artwork.id);
    if (index >= 0) {
      artworks[index] = artwork;
    } else {
      artworks.add(artwork);
    }
    saveArtworks(artworks);
  }

  // --- Comments ---
  static List<CommentModel> getComments() {
    final list = _prefs.getStringList('comments') ?? [];
    return list.map((item) => CommentModel.fromJson(jsonDecode(item))).toList();
  }

  static void saveComments(List<CommentModel> comments) {
    final list = comments.map((c) => jsonEncode(c.toJson())).toList();
    _prefs.setStringList('comments', list);
  }

  static void saveComment(CommentModel comment) {
    final comments = getComments();
    final index = comments.indexWhere((c) => c.id == comment.id);
    if (index >= 0) {
      comments[index] = comment;
    } else {
      comments.add(comment);
    }
    saveComments(comments);
  }

  // --- Collections ---
  static List<CollectionModel> getCollections() {
    final list = _prefs.getStringList('collections') ?? [];
    return list.map((item) => CollectionModel.fromJson(jsonDecode(item))).toList();
  }

  static void saveCollections(List<CollectionModel> collections) {
    final list = collections.map((c) => jsonEncode(c.toJson())).toList();
    _prefs.setStringList('collections', list);
  }

  static void saveCollection(CollectionModel collection) {
    final collections = getCollections();
    final index = collections.indexWhere((c) => c.id == collection.id);
    if (index >= 0) {
      collections[index] = collection;
    } else {
      collections.add(collection);
    }
    saveCollections(collections);
  }

  static void deleteCollection(String collectionId) {
    final collections = getCollections();
    collections.removeWhere((c) => c.id == collectionId);
    saveCollections(collections);
  }

  // --- Notifications ---
  static List<NotificationModel> getNotifications() {
    final list = _prefs.getStringList('notifications') ?? [];
    return list.map((item) => NotificationModel.fromJson(jsonDecode(item))).toList();
  }

  static void saveNotifications(List<NotificationModel> notifications) {
    final list = notifications.map((n) => jsonEncode(n.toJson())).toList();
    _prefs.setStringList('notifications', list);
  }

  static void saveNotification(NotificationModel notification) {
    final notifications = getNotifications();
    final index = notifications.indexWhere((n) => n.id == notification.id);
    if (index >= 0) {
      notifications[index] = notification;
    } else {
      notifications.insert(0, notification); // Insert new notifications at top
    }
    saveNotifications(notifications);
  }

  // --- Auth Session ---
  static String? getCurrentUserId() {
    return _prefs.getString('current_user_id');
  }

  static void setCurrentUserId(String? userId) {
    if (userId == null) {
      _prefs.remove('current_user_id');
    } else {
      _prefs.setString('current_user_id', userId);
    }
  }

  // --- Settings ---
  static bool isDarkMode() {
    return _prefs.getBool('is_dark_mode') ?? true; // Dark mode by default
  }

  static void setDarkMode(bool isDark) {
    _prefs.setBool('is_dark_mode', isDark);
  }

  static String getLanguage() {
    return _prefs.getString('language_code') ?? 'en';
  }

  static void setLanguage(String code) {
    _prefs.setString('language_code', code);
  }
}
