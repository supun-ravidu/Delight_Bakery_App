import 'package:cloud_firestore/cloud_firestore.dart';

class BlogPost {
  final String id;
  final String title;
  final String content;
  final String featuredImage;
  final String authorId;
  final String authorName;
  final String status; // 'draft' or 'published'
  final DateTime createdAt;
  final DateTime updatedAt;
  final int viewCount;
  final List<String> tags;

  BlogPost({
    required this.id,
    required this.title,
    required this.content,
    required this.featuredImage,
    required this.authorId,
    required this.authorName,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.viewCount = 0,
    this.tags = const [],
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'featuredImage': featuredImage,
      'authorId': authorId,
      'authorName': authorName,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'viewCount': viewCount,
      'tags': tags,
    };
  }

  // Create from Firestore document
  factory BlogPost.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return BlogPost(
      id: doc.id,
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      featuredImage: data['featuredImage'] ?? '',
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? 'Admin',
      status: data['status'] ?? 'draft',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      viewCount: data['viewCount'] ?? 0,
      tags: List<String>.from(data['tags'] ?? []),
    );
  }

  // Copy with method for updates
  BlogPost copyWith({
    String? title,
    String? content,
    String? featuredImage,
    String? status,
    DateTime? updatedAt,
    int? viewCount,
    List<String>? tags,
  }) {
    return BlogPost(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      featuredImage: featuredImage ?? this.featuredImage,
      authorId: authorId,
      authorName: authorName,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      viewCount: viewCount ?? this.viewCount,
      tags: tags ?? this.tags,
    );
  }
}

