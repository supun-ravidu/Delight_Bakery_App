class Review {
  final String id;
  final String userName;
  final String userImageUrl;
  final int rating; // 1-5 stars
  final String reviewText;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.userName,
    required this.userImageUrl,
    required this.rating,
    required this.reviewText,
    required this.createdAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userName': userName,
      'userImageUrl': userImageUrl,
      'rating': rating,
      'reviewText': reviewText,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create Review from Firestore document
  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: map['id'] ?? '',
      userName: map['userName'] ?? 'Anonymous',
      userImageUrl: map['userImageUrl'] ?? '',
      rating: (map['rating'] ?? 5).toInt(),
      reviewText: map['reviewText'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }
}

