import '../models/post_model.dart';
import 'posts_repository.dart';
import '../datasources/posts_remote_data_source.dart';

class PostsRepositoryImpl implements PostsRepository {
  final PostsRemoteDataSource _remote;

  PostsRepositoryImpl(this._remote);

  @override
  Future<List<Post>> getAllPosts({String? token}) {
    return _remote.getAllPosts(token: token);
  }

  @override
  Future<Post> getPostById(int id, {String? token}) {
    return _remote.getPostById(id, token: token);
  }

  @override
  Future<List<Post>> getPostsByUserId(int userId, {String? token}) {
    return _remote.getPostsByUserId(userId, token: token);
  }

  @override
  Future<Post> addPost({
    required String title,
    required String body,
    required int userId,
    String? token,
  }) {
    return _remote.addPost(
      title: title,
      body: body,
      userId: userId,
      token: token,
    );
  }

  @override
  Future<Post> updatePost(Post post, {String? token}) {
    return _remote.updatePost(post, token: token);
  }

  @override
  Future<void> deletePost(int id, {String? token}) {
    return _remote.deletePost(id, token: token);
  }
}

