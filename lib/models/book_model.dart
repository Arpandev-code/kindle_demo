import 'dart:convert';

class BookModel {
  final String id;
  final String title;

  BookModel({required this.id, required this.title});

  Map<String, dynamic> toJson() => {'id': id, 'title': title};

  factory BookModel.fromJson(Map<String, dynamic> json) =>
      BookModel(id: json['id'], title: json['title']);

  String toJsonString() => jsonEncode(toJson());

  factory BookModel.fromJsonString(String jsonString) =>
      BookModel.fromJson(jsonDecode(jsonString));
}
