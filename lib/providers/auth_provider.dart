import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  final Set<String> _followedArtistIds = {};
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  bool get isArtist => _currentUser?.role == 'Artist';

  AuthProvider() {
    _loadSession();
  }

  Future<void> _loadSession() async {
    final cachedId = StorageService.getCurrentUserId();
    if (cachedId != null) {
      final users = StorageService.getUsers();
      final user = users.firstWhere((u) => u.id == cachedId, orElse: () => UserModel(id: '', name: '', email: '', role: ''));
      if (user.id.isNotEmpty) {
        _currentUser = user;
        await _loadFollows();
      }
    }
    notifyListeners();
  }

  Future<void> _loadFollows() async {
    if (_currentUser == null) return;
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('following_${_currentUser!.id}') ?? [];
    _followedArtistIds.clear();
    _followedArtistIds.addAll(list);
  }

  Future<void> _saveFollows() async {
    if (_currentUser == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('following_${_currentUser!.id}', _followedArtistIds.toList());
  }

  Future<bool> register(
    String name,
    String email,
    String password,
    String role, {
    String bio = '',
    String profilePictureUrl = '',
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800)); // Simulate network latency

    final users = StorageService.getUsers();
    final exists = users.any((u) => u.email.toLowerCase() == email.toLowerCase());
    if (exists) {
      _isLoading = false;
      notifyListeners();
      return false; // Email already in use
    }

    // Assign default aesthetic profile picture if empty
    String finalPic = profilePictureUrl;
    if (finalPic.isEmpty) {
      final hash = name.hashCode.abs() % 100;
      finalPic = 'https://picsum.photos/id/$hash/150/150';
    }

    final newUser = UserModel(
      id: const Uuid().v4(),
      name: name,
      email: email,
      role: role,
      bio: bio,
      profilePictureUrl: finalPic,
      followersCount: 0,
      followingCount: 0,
    );

    StorageService.saveUser(newUser);
    _currentUser = newUser;
    StorageService.setCurrentUserId(newUser.id);
    _followedArtistIds.clear();
    await _saveFollows();

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600)); // Simulate network latency

    final users = StorageService.getUsers();
    // For mock auth, any password works if the email exists!
    final user = users.firstWhere(
      (u) => u.email.toLowerCase() == email.toLowerCase(),
      orElse: () => UserModel(id: '', name: '', email: '', role: ''),
    );

    if (user.id.isEmpty) {
      _isLoading = false;
      notifyListeners();
      return false; // User not found
    }

    _currentUser = user;
    StorageService.setCurrentUserId(user.id);
    await _loadFollows();

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _currentUser = null;
    _followedArtistIds.clear();
    StorageService.setCurrentUserId(null);
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String bio,
    required String profilePictureUrl,
    required String instagramLink,
    required String twitterLink,
  }) async {
    if (_currentUser == null) return;

    final updatedUser = _currentUser!.copyWith(
      name: name,
      bio: bio,
      profilePictureUrl: profilePictureUrl,
      instagramLink: instagramLink,
      twitterLink: twitterLink,
    );

    StorageService.saveUser(updatedUser);
    _currentUser = updatedUser;
    notifyListeners();
  }

  bool isFollowing(String artistId) {
    return _followedArtistIds.contains(artistId);
  }

  Future<void> toggleFollow(String artistId) async {
    if (_currentUser == null || artistId == _currentUser!.id) return;

    final users = StorageService.getUsers();
    final artistIndex = users.indexWhere((u) => u.id == artistId);
    if (artistIndex < 0) return;

    var artist = users[artistIndex];

    if (_followedArtistIds.contains(artistId)) {
      _followedArtistIds.remove(artistId);
      artist = artist.copyWith(followersCount: (artist.followersCount - 1).clamp(0, 999999));
      _currentUser = _currentUser!.copyWith(followingCount: (_currentUser!.followingCount - 1).clamp(0, 999999));
    } else {
      _followedArtistIds.add(artistId);
      artist = artist.copyWith(followersCount: artist.followersCount + 1);
      _currentUser = _currentUser!.copyWith(followingCount: _currentUser!.followingCount + 1);
    }

    // Save both updated user records back to store
    StorageService.saveUser(artist);
    StorageService.saveUser(_currentUser!);
    await _saveFollows();
    notifyListeners();
  }

  UserModel? getArtistProfile(String artistId) {
    final users = StorageService.getUsers();
    final index = users.indexWhere((u) => u.id == artistId);
    return index >= 0 ? users[index] : null;
  }
}
