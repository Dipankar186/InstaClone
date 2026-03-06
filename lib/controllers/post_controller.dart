import 'package:get/get.dart';
import '../data/models/post_model.dart';
import '../data/repositories/post_repository.dart';
import 'package:uuid/uuid.dart';

class PostController extends GetxController {
  final PostRepository _postRepository;
  
  // Observable list of posts for UI to react
  var posts = <PostModel>[].obs;
  var isLoading = false.obs;

  PostController({PostRepository? repository}) 
    : _postRepository = repository ?? PostRepository();

  @override
  void onInit() {
    super.onInit();
    // 5️⃣ FUNCTIONAL FEATURES: Load posts when app starts
    loadPosts(); 
  }

  // Load posts
  Future<void> loadPosts() async {
    try {
      isLoading(true);
      final loadedPosts = await _postRepository.loadPosts();
      posts.assignAll(loadedPosts);
    } catch (e) {
      Get.snackbar('Error Error', 'Failed to load posts: $e');
    } finally {
      isLoading(false);
    }
  }

  // Add a new post
  Future<void> addPost({
    required String content,
    required List<String> mediaPaths,
    required String visibility,
    bool isDraft = false,
  }) async {
    try {
      final uuid = Uuid();
      final newPost = PostModel(
        id: uuid.v4(),
        content: content,
        mediaPaths: mediaPaths,
        visibility: visibility,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        isDraft: isDraft,
      );

      // Save post locally in Sqflite
      await _postRepository.addPost(newPost);
      
      // Update the local list
      // 5️⃣ FUNCTIONAL FEATURES: Show posts in FeedScreen (latest first)
      posts.insert(0, newPost);
      
      Get.snackbar('Success', 'Post created successfully!');
    } catch (e) {
      Get.snackbar('Error', 'Failed to create post: $e');
    }
  }

  // Delete a post
  Future<void> deletePost(String id) async {
    try {
      await _postRepository.deletePost(id);
      posts.removeWhere((post) => post.id == id);
      Get.snackbar('Success', 'Post deleted!');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete post: $e');
    }
  }

  // Toggle like status (bonus)
  Future<void> toggleLike(String id) async {
    try {
      final int index = posts.indexWhere((post) => post.id == id);
      if (index != -1) {
        final currentPost = posts[index];
        final isLiked = currentPost.likes > 0; // Simple logic: 1 like per user local memory
        final updatedPost = currentPost.copyWith(
          likes: isLiked ? 0 : 1,
        );
        
        await _postRepository.updatePost(updatedPost);
        posts[index] = updatedPost;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to toggle like: $e');
    }
  }

  // Add a comment
  Future<void> addComment(String id, String commentText) async {
    try {
      final int index = posts.indexWhere((post) => post.id == id);
      if (index != -1) {
        final currentPost = posts[index];
        final updatedComments = List<String>.from(currentPost.comments)..add(commentText);
        final updatedPost = currentPost.copyWith(
          comments: updatedComments,
        );
        
        await _postRepository.updatePost(updatedPost);
        posts[index] = updatedPost;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to add comment: $e');
    }
  }
}
