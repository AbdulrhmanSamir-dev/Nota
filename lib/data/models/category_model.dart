import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryModel {
  final String id;
  final String name;
  final String userId;
  final DateTime? createdAt;

  CategoryModel({
    this.createdAt,
    required this.userId,
    required this.id,
    required this.name,
  });

  factory CategoryModel.fromFirebase(Map<String, dynamic> date, String id) {
    return CategoryModel(
      id: id,
      name: date['name'] ?? '',
      userId: date['userId'] ?? '',
      createdAt:
          date['createdAt'] != null
              ? (date['createdAt'] as Timestamp).toDate()
              : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'userId': userId,
      'createdAt': createdAt?? FieldValue.serverTimestamp(),
    };
  }
}
