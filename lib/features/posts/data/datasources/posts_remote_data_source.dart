import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../models/post_model.dart';

class PostsRemoteDataSource {
  PostsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<Post>> getAllPosts({String? token}) async {
    final response = await _dio.get(
      ApiEndpoints.posts,
      options: Options(headers: _authHeader(token)),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load posts');
    }
    final data = response.data as Map<String, dynamic>;
    final postsJson = data['posts'] as List<dynamic>;
    return postsJson
        .map((e) => Post.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Post> getPostById(int id, {String? token}) async {
    final response = await _dio.get(
      ApiEndpoints.postById(id),
      options: Options(headers: _authHeader(token)),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load post');
    }
    final data = response.data as Map<String, dynamic>;
    return Post.fromJson(data);
  }

  Future<List<Post>> getPostsByUserId(int userId, {String? token}) async {
    final response = await _dio.get(
      ApiEndpoints.postsByUser(userId),
      options: Options(headers: _authHeader(token)),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load user posts');
    }
    final data = response.data as Map<String, dynamic>;
    final postsJson = data['posts'] as List<dynamic>;
    return postsJson
        .map((e) => Post.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Post> addPost({
    required String title,
    required String body,
    required int userId,
    String? token,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.addPost,
      data: {
        'title': title,
        'body': body,
        'userId': userId,
      },
      options: Options(headers: _authHeader(token)),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to add post');
    }
    final data = response.data as Map<String, dynamic>;
    return Post.fromJson(data);
  }

  Future<Post> updatePost(Post post, {String? token}) async {
    final response = await _dio.put(
      ApiEndpoints.postById(post.id),
      data: {
        'title': post.title,
        'body': post.body,
      },
      options: Options(headers: _authHeader(token)),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update post');
    }
    final data = response.data as Map<String, dynamic>;
    return Post.fromJson(data);
  }

  Future<void> deletePost(int id, {String? token}) async {
    final response = await _dio.delete(
      ApiEndpoints.postById(id),
      options: Options(headers: _authHeader(token)),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete post');
    }
  }

  Map<String, String> _authHeader(String? token) {
    if (token == null || token.isEmpty) return {};
    return {'Authorization': 'Bearer $token'};
  }
}

