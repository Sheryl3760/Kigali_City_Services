import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/service_listing.dart';
import '../services/firestore_service.dart';

enum LoadingState { idle, loading, loaded, error }

class ListingsProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();
  StreamSubscription<List<ServiceListing>>? _sub;

  List<ServiceListing> _allListings = [];
  List<String> _bookmarkedIds = [];
  String _uid = '';

  String _selectedCategory = 'All';
  String _searchQuery = '';
  LoadingState _state = LoadingState.idle;
  String? _errorMessage;

  LoadingState get state => _state;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _state == LoadingState.loading;

  List<ServiceListing> get listings {
    return _allListings
        .where((l) {
          final matchCat =
              _selectedCategory == 'All' || l.category == _selectedCategory;
          final matchSearch = _searchQuery.isEmpty ||
              l.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              l.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              l.address.toLowerCase().contains(_searchQuery.toLowerCase());
          return matchCat && matchSearch;
        })
        .map((l) => l.copyWith(isBookmarked: _bookmarkedIds.contains(l.id)))
        .toList();
  }

  List<ServiceListing> get myListings =>
      _allListings.where((l) => l.createdBy == _uid).toList();

  List<ServiceListing> get bookmarkedListings =>
      _allListings.where((l) => _bookmarkedIds.contains(l.id)).toList();

  // ─── INIT ─────────────────────────────────────────────────────

  void init(String uid) {
    _uid = uid;
    _state = LoadingState.loading;
    notifyListeners();
    _loadBookmarks();
    _subscribe();
  }

  void _subscribe() {
    _sub?.cancel();
    _sub = _service.getListingsStream().listen(
      (listings) {
        _allListings = listings;
        _state = LoadingState.loaded;
        notifyListeners();
      },
      onError: (_) {
        _errorMessage = 'Failed to load listings.';
        _state = LoadingState.error;
        notifyListeners();
      },
    );
    // Seed mock data to Firestore if the collection is empty
    _service.seedIfEmpty();
  }

  Future<void> _loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    _bookmarkedIds = prefs.getStringList('bookmarks') ?? [];
    notifyListeners();
  }

  Future<void> _saveBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('bookmarks', _bookmarkedIds);
  }

  // ─── FILTER ───────────────────────────────────────────────────

  void setCategory(String cat) {
    _selectedCategory = cat;
    notifyListeners();
  }

  void setSearch(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  // ─── CRUD ─────────────────────────────────────────────────────

  Future<void> createListing({required ServiceListing listing}) async {
    await _service.createListing(listing);
  }

  Future<void> updateListing({required ServiceListing listing}) async {
    await _service.updateListing(listing);
  }

  Future<void> deleteListing(String id) async {
    await _service.deleteListing(id);
  }

  Future<void> toggleBookmark(String uid, String listingId) async {
    if (_bookmarkedIds.contains(listingId)) {
      _bookmarkedIds.remove(listingId);
    } else {
      _bookmarkedIds.add(listingId);
    }
    notifyListeners();
    await _saveBookmarks();
  }

  // ─── REVIEWS ──────────────────────────────────────────────────

  Stream<List<ReviewModel>> getReviewsStream(String listingId) =>
      Stream.value([]);

  Future<void> submitReview(
      {required String listingId, required ReviewModel review}) async {}

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

// ─── THEME PROVIDER ───────────────────────────────────────────

class ThemeProvider extends ChangeNotifier {
  bool _isDark = true;
  bool get isDark => _isDark;

  ThemeProvider() {
    _load();
  }

  void toggle() {
    _isDark = !_isDark;
    _save();
    notifyListeners();
  }

  void _load() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool('isDark') ?? true;
    notifyListeners();
  }

  void _save() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('isDark', _isDark);
  }
}
