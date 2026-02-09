import '../models/post_model.dart';

abstract class PostsRepository {
  Future<List<Post>> getAllPosts({String? token});

  Future<Post> getPostById(int id, {String? token});

  Future<List<Post>> getPostsByUserId(int userId, {String? token});

  Future<Post> addPost({
    required String title,
    required String body,
    required int userId,
    String? token,
  });

  Future<Post> updatePost(Post post, {String? token});

  Future<void> deletePost(int id, {String? token});
}

