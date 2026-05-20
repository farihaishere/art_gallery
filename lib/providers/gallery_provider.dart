import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/artwork_model.dart';
import '../models/comment_model.dart';
import '../services/storage_service.dart';

class GalleryProvider extends ChangeNotifier {
  List<ArtworkModel> _artworks = [];
  List<CommentModel> _comments = [];
  
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedSort = 'Newest'; // 'Newest', 'Likes', 'Views'
  final Set<String> _likedArtworkIds = {};

  List<ArtworkModel> get artworks => _artworks;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedSort => _selectedSort;

  GalleryProvider() {
    _loadData();
  }

  void _loadData() {
    _artworks = StorageService.getArtworks();
    _comments = StorageService.getComments();
    
    // Sort initially by newest
    _sortArtworks();
  }

  void refresh() {
    _loadData();
    notifyListeners();
  }

  // --- Search & Filtering & Sorting ---
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSort(String sort) {
    _selectedSort = sort;
    _sortArtworks();
    notifyListeners();
  }

  List<ArtworkModel> get filteredArtworks {
    var list = List<ArtworkModel>.from(_artworks);

    // Apply category filter
    if (_selectedCategory != 'All') {
      list = list.where((art) => art.category.toLowerCase() == _selectedCategory.toLowerCase()).toList();
    }

    // Apply search query filter
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((art) =>
          art.title.toLowerCase().contains(q) ||
          art.artistName.toLowerCase().contains(q) ||
          art.description.toLowerCase().contains(q) ||
          art.tags.any((tag) => tag.toLowerCase().contains(q)) ||
          art.category.toLowerCase().contains(q)).toList();
    }

    // Re-apply sorting on the filtered list (in case items changed)
    _sortList(list);
    return list;
  }

  // Get autocomplete suggestions based on the search query
  List<String> getSearchSuggestions(String query) {
    if (query.trim().isEmpty) return [];
    final q = query.toLowerCase().trim();
    final suggestions = <String>{};

    for (var art in _artworks) {
      if (art.title.toLowerCase().contains(q)) {
        suggestions.add(art.title);
      }
      if (art.artistName.toLowerCase().contains(q)) {
        suggestions.add(art.artistName);
      }
      for (var tag in art.tags) {
        if (tag.toLowerCase().contains(q)) {
          suggestions.add('#$tag');
        }
      }
    }
    return suggestions.take(6).toList();
  }

  void _sortArtworks() {
    _sortList(_artworks);
  }

  void _sortList(List<ArtworkModel> list) {
    if (_selectedSort == 'Newest') {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else if (_selectedSort == 'Likes') {
      list.sort((a, b) => b.likesCount.compareTo(a.likesCount));
    } else if (_selectedSort == 'Views') {
      list.sort((a, b) => b.viewsCount.compareTo(a.viewsCount));
    }
  }

  // --- Artwork View & Likes ---
  void incrementViews(String artworkId) {
    final index = _artworks.indexWhere((art) => art.id == artworkId);
    if (index >= 0) {
      final updated = _artworks[index].copyWith(viewsCount: _artworks[index].viewsCount + 1);
      _artworks[index] = updated;
      StorageService.saveArtwork(updated);
      notifyListeners();
    }
  }

  bool isLiked(String artworkId) {
    return _likedArtworkIds.contains(artworkId);
  }

  void toggleLike(String artworkId, {String? currentUserId}) {
    final index = _artworks.indexWhere((art) => art.id == artworkId);
    if (index < 0) return;

    final artwork = _artworks[index];
    ArtworkModel updated;

    if (_likedArtworkIds.contains(artworkId)) {
      _likedArtworkIds.remove(artworkId);
      updated = artwork.copyWith(likesCount: (artwork.likesCount - 1).clamp(0, 999999));
    } else {
      _likedArtworkIds.add(artworkId);
      updated = artwork.copyWith(likesCount: artwork.likesCount + 1);
    }

    _artworks[index] = updated;
    StorageService.saveArtwork(updated);
    notifyListeners();
  }

  // --- Upload Art ---
  Future<bool> uploadArtwork({
    required String title,
    required String description,
    required String imageUrl,
    required String artistId,
    required String artistName,
    required String artistProfilePicture,
    required String category,
    required List<String> tags,
    required bool isForSale,
    required double price,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1000)); // Simulate processing

    final newArt = ArtworkModel(
      id: const Uuid().v4(),
      title: title,
      description: description,
      imageUrl: imageUrl,
      artistId: artistId,
      artistName: artistName,
      artistProfilePicture: artistProfilePicture,
      category: category,
      tags: tags,
      isForSale: isForSale,
      price: price,
      likesCount: 0,
      viewsCount: 0,
      createdAt: DateTime.now(),
    );

    _artworks.insert(0, newArt);
    StorageService.saveArtwork(newArt);
    _sortArtworks();
    notifyListeners();
    return true;
  }

  // --- Comments & Replies ---
  List<CommentModel> getCommentsForArtwork(String artworkId) {
    return _comments.where((c) => c.artworkId == artworkId).toList();
  }

  void addComment(String artworkId, String userId, String userName, String userProfilePic, String content) {
    final newComment = CommentModel(
      id: const Uuid().v4(),
      artworkId: artworkId,
      userId: userId,
      userName: userName,
      userProfilePicture: userProfilePic,
      content: content,
      createdAt: DateTime.now(),
      replies: [],
    );

    _comments.insert(0, newComment);
    StorageService.saveComment(newComment);
    notifyListeners();
  }

  void replyToComment(
    String artworkId,
    String parentCommentId,
    String userId,
    String userName,
    String userProfilePic,
    String content,
  ) {
    final index = _comments.indexWhere((c) => c.id == parentCommentId);
    if (index < 0) return;

    final parentComment = _comments[index];
    final newReply = CommentModel(
      id: const Uuid().v4(),
      artworkId: artworkId,
      userId: userId,
      userName: userName,
      userProfilePicture: userProfilePic,
      content: content,
      createdAt: DateTime.now(),
      parentId: parentCommentId,
    );

    final updatedReplies = List<CommentModel>.from(parentComment.replies)..add(newReply);
    final updatedParent = parentComment.copyWith(replies: updatedReplies);

    _comments[index] = updatedParent;
    StorageService.saveComment(updatedParent);
    notifyListeners();
  }
}
