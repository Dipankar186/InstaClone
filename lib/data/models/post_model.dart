import 'dart:convert';

class PostModel {
  final String id;
  final String content;
  final List<String> mediaPaths;
  final String visibility; // 'Public', 'Friends', 'Only Me'
  final int createdAt; // Timestamp
  final int likes;
  final bool isDraft; // Bonus feature
  final List<String> comments;

  PostModel({
    required this.id,
    required this.content,
    required this.mediaPaths,
    required this.visibility,
    required this.createdAt,
    this.likes = 0,
    this.isDraft = false,
    this.comments = const [],
  });

  // Convert a PostModel into a Map to store in Sqflite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      // store mediaPaths as JSON list string
      'mediaPaths': jsonEncode(mediaPaths),
      'visibility': visibility,
      'createdAt': createdAt,
      'likes': likes,
      'isDraft': isDraft ? 1 : 0,
      'comments': jsonEncode(comments),
    };
  }

  // Extract a PostModel from a Map retrieved from Sqflite.
  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(
      id: map['id'],
      content: map['content'],
      // decode JSON string back to List<String>
      mediaPaths: map['mediaPaths'] != null
          ? List<String>.from(jsonDecode(map['mediaPaths']))
          : [],
      visibility: map['visibility'],
      createdAt: map['createdAt'],
      likes: map['likes'] ?? 0,
      isDraft: map['isDraft'] == 1,
      comments: map['comments'] != null
          ? List<String>.from(jsonDecode(map['comments']))
          : [],
    );
  }

  // Create a copy with modified values
  PostModel copyWith({
    String? id,
    String? content,
    List<String>? mediaPaths,
    String? visibility,
    int? createdAt,
    int? likes,
    bool? isDraft,
    List<String>? comments,
  }) {
    return PostModel(
      id: id ?? this.id,
      content: content ?? this.content,
      mediaPaths: mediaPaths ?? this.mediaPaths,
      visibility: visibility ?? this.visibility,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
      isDraft: isDraft ?? this.isDraft,
      comments: comments ?? this.comments,
    );
  }
}
