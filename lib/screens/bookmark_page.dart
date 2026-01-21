import 'package:flutter/material.dart';
import '../models/bookmark_model.dart';
import '../services/bookmark_service.dart';

class BookmarkPage extends StatefulWidget {
  const BookmarkPage({super.key});

  @override
  State<BookmarkPage> createState() => _BookmarkPageState();
}

class _BookmarkPageState extends State<BookmarkPage> {
  Map<String, List<BookmarkModel>> groupedBookmarks = {};
  bool isLoading = true;
  Set<String> expandedBooks = {};

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    setState(() => isLoading = true);
    final bookmarks = await BookmarkService.getBookmarksGroupedByBook();
    setState(() {
      groupedBookmarks = bookmarks;
      // Expand all books by default
      expandedBooks = bookmarks.keys.toSet();
      isLoading = false;
    });
  }

  Future<void> _removeBookmark(BookmarkModel bookmark) async {
    await BookmarkService.removeBookmark(bookmark.bookId, bookmark.pageNo);
    _loadBookmarks();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Removed bookmark for Page ${bookmark.pageNo}'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _toggleExpanded(String bookId) {
    setState(() {
      if (expandedBooks.contains(bookId)) {
        expandedBooks.remove(bookId);
      } else {
        expandedBooks.add(bookId);
      }
    });
  }

  void _navigateToPage(BookmarkModel bookmark) {
    Navigator.pop(context, {
      'bookId': bookmark.bookId,
      'pageNo': bookmark.pageNo,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks'), elevation: 2),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : groupedBookmarks.isEmpty
          ? _buildEmptyState()
          : _buildBookmarkList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bookmark_border, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No Bookmarks Yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the bookmark icon while reading\nto save your favorite pages',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildBookmarkList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: groupedBookmarks.length,
      itemBuilder: (context, index) {
        final bookId = groupedBookmarks.keys.elementAt(index);
        final bookmarks = groupedBookmarks[bookId]!;
        final bookTitle = bookmarks.first.bookTitle;
        final isExpanded = expandedBooks.contains(bookId);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              // Book Header
              InkWell(
                onTap: () => _toggleExpanded(bookId),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.vertical(
                      top: const Radius.circular(12),
                      bottom: isExpanded
                          ? Radius.zero
                          : const Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.book, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bookTitle,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${bookmarks.length} page${bookmarks.length > 1 ? 's' : ''} bookmarked',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: Colors.grey[600],
                      ),
                    ],
                  ),
                ),
              ),
              // Pages List
              if (isExpanded)
                ...bookmarks.map((bookmark) => _buildPageTile(bookmark)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPageTile(BookmarkModel bookmark) {
    return InkWell(
      onTap: () => _navigateToPage(bookmark),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey[200]!)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '${bookmark.pageNo}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Page ${bookmark.pageNo}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Text(
                    _formatDate(bookmark.timestamp),
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _showDeleteConfirmation(bookmark),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _showDeleteConfirmation(BookmarkModel bookmark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Bookmark?'),
        content: Text('Remove bookmark for Page ${bookmark.pageNo}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _removeBookmark(bookmark);
            },
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
