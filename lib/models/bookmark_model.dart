import 'dart:convert';

class BookmarkModel {
  final String bookId;
  final String bookTitle;
  final int pageNo;
  final DateTime timestamp;

  BookmarkModel({
    required this.bookId,
    required this.bookTitle,
    required this.pageNo,
    required this.timestamp,
  });

  /// Unique key for this bookmark
  String get key => '${bookId}_$pageNo';

  Map<String, dynamic> toJson() => {
    'bookId': bookId,
    'bookTitle': bookTitle,
    'pageNo': pageNo,
    'timestamp': timestamp.toIso8601String(),
  };

  factory BookmarkModel.fromJson(Map<String, dynamic> json) => BookmarkModel(
    bookId: json['bookId'],
    bookTitle: json['bookTitle'],
    pageNo: json['pageNo'],
    timestamp: DateTime.parse(json['timestamp']),
  );

  String toJsonString() => jsonEncode(toJson());

  factory BookmarkModel.fromJsonString(String jsonString) =>
      BookmarkModel.fromJson(jsonDecode(jsonString));
}
