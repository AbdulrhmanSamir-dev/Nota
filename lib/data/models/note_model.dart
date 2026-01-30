import 'package:cloud_firestore/cloud_firestore.dart';

class NoteModel {
  final String id;
  final String title;
  final String content;
  final String userId;
  final String categoryId;
  final bool isFav;
  final int? notificationId;
  final Timestamp createdAt;
  final String? imageUrl;
  final Timestamp? reminderAt;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.userId,
    required this.categoryId,
    required this.isFav,
    this.notificationId,
    required this.createdAt,
    this.imageUrl,
    this.reminderAt,
  });

  Map<String, dynamic> toMap({bool forUpdate = false}) {
    final map = {
      'title': title,
      'content': content,
      'userId': userId,
      'categoryId': categoryId,
      'isFav': isFav,
      'notificationId': notificationId,
      'createdAt': createdAt,
      'imageUrl': imageUrl,
      'reminderAt': reminderAt,
    };
    if (!forUpdate) map['createdAt'] = FieldValue.serverTimestamp();
    return map;
  }

  factory NoteModel.fromFirestore(Map<String, dynamic> data, String docId) {
    return NoteModel(
      id: docId,
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      userId: data['userId'] ?? '',
      categoryId: data['categoryId'] ?? '',
      isFav: data['isFav'] ?? false,
      notificationId: data['notificationId'],
      createdAt: data['createdAt'] ?? Timestamp.now(),
      imageUrl: data['imageUrl'],
      reminderAt: data['reminderAt'],
    );
  }
  NoteModel copyWith({
    String? id,
    String? title,
    String? content,
    String? userId,
    String? categoryId,
    bool? isFav,
    int? notificationId,
    Timestamp? createdAt,
    String? imageUrl,
    Timestamp? reminderAt,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      isFav: isFav ?? this.isFav,
      notificationId: notificationId ?? this.notificationId,
      createdAt: createdAt ?? this.createdAt,
      imageUrl: imageUrl ?? this.imageUrl,
      reminderAt: reminderAt ?? this.reminderAt,
    );
  }

}
