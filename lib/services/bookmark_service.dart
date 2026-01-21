import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bookmark_model.dart';

class BookmarkService {
  static const String _bookmarksKey = 'bookmarks';

  /// Get all bookmarks
  static Future<List<BookmarkModel>> getAllBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? bookmarksJson = prefs.getString(_bookmarksKey);

    if (bookmarksJson == null || bookmarksJson.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(bookmarksJson);
    return decoded.map((json) => BookmarkModel.fromJson(json)).toList();
  }

  /// Add a bookmark
  static Future<void> addBookmark(BookmarkModel bookmark) async {
    final bookmarks = await getAllBookmarks();

    // Check if bookmark already exists
    final exists = bookmarks.any((b) => b.key == bookmark.key);
    if (exists) return;

    bookmarks.add(bookmark);
    await _saveBookmarks(bookmarks);
  }

  /// Remove a bookmark
  static Future<void> removeBookmark(String bookId, int pageNo) async {
    final bookmarks = await getAllBookmarks();
    final key = '${bookId}_$pageNo';
    bookmarks.removeWhere((b) => b.key == key);
    await _saveBookmarks(bookmarks);
  }

  /// Toggle bookmark (add if not exists, remove if exists)
  static Future<bool> toggleBookmark(BookmarkModel bookmark) async {
    final bookmarks = await getAllBookmarks();
    final exists = bookmarks.any((b) => b.key == bookmark.key);

    if (exists) {
      bookmarks.removeWhere((b) => b.key == bookmark.key);
      await _saveBookmarks(bookmarks);
      return false; // Bookmark removed
    } else {
      bookmarks.add(bookmark);
      await _saveBookmarks(bookmarks);
      return true; // Bookmark added
    }
  }

  /// Check if a page is bookmarked
  static Future<bool> isBookmarked(String bookId, int pageNo) async {
    final bookmarks = await getAllBookmarks();
    final key = '${bookId}_$pageNo';
    return bookmarks.any((b) => b.key == key);
  }

  /// Get bookmarks grouped by book
  static Future<Map<String, List<BookmarkModel>>>
  getBookmarksGroupedByBook() async {
    final bookmarks = await getAllBookmarks();
    final Map<String, List<BookmarkModel>> grouped = {};

    for (final bookmark in bookmarks) {
      if (!grouped.containsKey(bookmark.bookId)) {
        grouped[bookmark.bookId] = [];
      }
      grouped[bookmark.bookId]!.add(bookmark);
    }

    // Sort pages within each book
    for (final key in grouped.keys) {
      grouped[key]!.sort((a, b) => a.pageNo.compareTo(b.pageNo));
    }

    return grouped;
  }

  /// Save bookmarks to shared preferences
  static Future<void> _saveBookmarks(List<BookmarkModel> bookmarks) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(bookmarks.map((b) => b.toJson()).toList());
    await prefs.setString(_bookmarksKey, encoded);
  }
}
