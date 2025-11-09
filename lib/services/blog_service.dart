import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/blog_post.dart';

class BlogService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'blog_posts';

  // Add new blog post
  Future<void> addBlogPost(BlogPost post) async {
    try {
      await _firestore.collection(collection).add(post.toMap());
    } catch (e) {
      throw Exception('Error adding blog post: $e');
    }
  }

  // Update blog post
  Future<void> updateBlogPost(BlogPost post) async {
    try {
      await _firestore.collection(collection).doc(post.id).update(post.toMap());
    } catch (e) {
      throw Exception('Error updating blog post: $e');
    }
  }

  // Delete blog post
  Future<void> deleteBlogPost(String id) async {
    try {
      await _firestore.collection(collection).doc(id).delete();
    } catch (e) {
      throw Exception('Error deleting blog post: $e');
    }
  }

  // Get all blog posts (for admin)
  Stream<List<BlogPost>> getAllBlogPosts() {
    return _firestore
        .collection(collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => BlogPost.fromFirestore(doc)).toList());
  }

  // Get published blog posts (for users)
  // Changed to avoid composite index requirement
  Stream<List<BlogPost>> getPublishedBlogPosts() {
    return _firestore
        .collection(collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          final allPosts = snapshot.docs.map((doc) => BlogPost.fromFirestore(doc)).toList();
          // Filter published posts in memory to avoid composite index
          return allPosts.where((post) => post.status == 'published').toList();
        });
  }

  // Get single blog post
  Future<BlogPost?> getBlogPost(String id) async {
    try {
      final doc = await _firestore.collection(collection).doc(id).get();
      if (doc.exists) {
        return BlogPost.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Error getting blog post: $e');
    }
  }

  // Increment view count
  Future<void> incrementViewCount(String id) async {
    try {
      await _firestore.collection(collection).doc(id).update({
        'viewCount': FieldValue.increment(1),
      });
    } catch (e) {
      // Silent fail for view count
    }
  }

  // Change post status
  Future<void> changePostStatus(String id, String status) async {
    try {
      await _firestore.collection(collection).doc(id).update({
        'status': status,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Error changing post status: $e');
    }
  }
}
