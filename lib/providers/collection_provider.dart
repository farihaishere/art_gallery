import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/collection_model.dart';
import '../services/storage_service.dart';

class CollectionProvider extends ChangeNotifier {
  List<CollectionModel> _collections = [];

  List<CollectionModel> get collections => _collections;

  CollectionProvider() {
    _loadCollections();
  }

  void _loadCollections() {
    _collections = StorageService.getCollections();
  }

  List<CollectionModel> getUserCollections(String userId) {
    final userColls = _collections.where((c) => c.userId == userId).toList();
    if (userColls.isEmpty) {
      // Create a default 'Favorites' collection for the user if they have none
      final defaultFav = CollectionModel(
        id: 'fav_$userId',
        userId: userId,
        name: 'Favorites',
        description: 'Your liked and saved digital artworks',
        artworkIds: [],
        createdAt: DateTime.now(),
      );
      _collections.add(defaultFav);
      StorageService.saveCollection(defaultFav);
      return [defaultFav];
    }
    return userColls;
  }

  Future<void> createCollection(String userId, String name, String description) async {
    final newColl = CollectionModel(
      id: const Uuid().v4(),
      userId: userId,
      name: name,
      description: description,
      artworkIds: [],
      createdAt: DateTime.now(),
    );

    _collections.add(newColl);
    StorageService.saveCollection(newColl);
    notifyListeners();
  }

  Future<void> deleteCollection(String id) async {
    _collections.removeWhere((c) => c.id == id);
    StorageService.deleteCollection(id);
    notifyListeners();
  }

  void toggleArtworkInCollection(String collectionId, String artworkId) {
    final index = _collections.indexWhere((c) => c.id == collectionId);
    if (index < 0) return;

    final collection = _collections[index];
    final updatedIds = List<String>.from(collection.artworkIds);

    if (updatedIds.contains(artworkId)) {
      updatedIds.remove(artworkId);
    } else {
      updatedIds.add(artworkId);
    }

    final updatedCollection = collection.copyWith(artworkIds: updatedIds);
    _collections[index] = updatedCollection;
    StorageService.saveCollection(updatedCollection);
    notifyListeners();
  }

  bool isArtworkInCollection(String collectionId, String artworkId) {
    final collection = _collections.firstWhere((c) => c.id == collectionId, 
      orElse: () => CollectionModel(id: '', userId: '', name: '', artworkIds: [], createdAt: DateTime.now()));
    return collection.artworkIds.contains(artworkId);
  }

  // Easy toggle helper for default Favorites folder
  void toggleFavorite(String userId, String artworkId) {
    // Force loaded collections initialization
    final userColls = getUserCollections(userId);
    final favCollection = userColls.firstWhere(
      (c) => c.name.toLowerCase() == 'favorites',
      orElse: () => userColls.first,
    );

    toggleArtworkInCollection(favCollection.id, artworkId);
  }

  bool isFavorited(String userId, String artworkId) {
    final userColls = getUserCollections(userId);
    final favCollection = userColls.firstWhere(
      (c) => c.name.toLowerCase() == 'favorites',
      orElse: () => userColls.first,
    );
    return isArtworkInCollection(favCollection.id, artworkId);
  }
}
