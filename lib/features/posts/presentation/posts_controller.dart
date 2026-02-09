import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dio/dio_provider.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/models/post_model.dart';
import '../data/repositories/posts_repository.dart';
import '../data/datasources/posts_remote_data_source.dart';
import '../data/repositories/posts_repository_impl.dart';

class PostsState {
  final List<Post> posts;
  final bool isLoading;
  final String? error;

  const PostsState({
    this.posts = const [],
    this.isLoading = false,
    this.error,
  });

  PostsState copyWith({
    List<Post>? posts,
    bool? isLoading,
    String? error,
  }) {
    return PostsState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  factory PostsState.initial() => const PostsState();
}

class PostsController extends StateNotifier<PostsState> {
  final Ref _ref;
  final PostsRepository _repository;

  PostsController(this._ref, this._repository)
      : super(PostsState.initial());

  String? get _token => _ref.read(authControllerProvider).token;
  int? get _userId => _ref.read(authControllerProvider).user?.id;

  Future<void> loadAllPosts() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final posts = await _repository.getAllPosts(token: _token);
      state = state.copyWith(
        posts: posts,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load posts: $e',
      );
    }
  }

  Future<Post?> getPostById(int id) async {
    try {
      final post = await _repository.getPostById(id, token: _token);
      return post;
    } catch (e) {
      state = state.copyWith(error: 'Failed to load post: $e');
      return null;
    }
  }

  Future<void> loadPostsByCurrentUser() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final userId = _userId;
      if (userId == null) {
        throw Exception('No logged in user');
      }
      final posts =
          await _repository.getPostsByUserId(userId, token: _token);
      state = state.copyWith(
        posts: posts,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load user posts: $e',
      );
    }
  }

  Future<void> addPost(String title, String body) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final userId = _userId;
      if (userId == null) {
        throw Exception('No logged in user');
      }
      final newPost = await _repository.addPost(
        title: title,
        body: body,
        userId: userId,
        token: _token,
      );
      state = state.copyWith(
        posts: [newPost, ...state.posts],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to add post: $e',
      );
    }
  }

  Future<void> updatePost(Post post) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final updated = await _repository.updatePost(post, token: _token);
      final updatedList = state.posts
          .map((p) => p.id == updated.id ? updated : p)
          .toList(growable: false);
      state = state.copyWith(
        posts: updatedList,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to update post: $e',
      );
    }
  }

  Future<void> deletePost(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.deletePost(id, token: _token);
      final updatedList =
          state.posts.where((p) => p.id != id).toList(growable: false);
      state = state.copyWith(
        posts: updatedList,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to delete post: $e',
      );
    }
  }
}

final postsControllerProvider =
    StateNotifierProvider<PostsController, PostsState>((ref) {
  final dio = ref.read(dioProvider);
  final remote = PostsRemoteDataSource(dio);
  final repo = PostsRepositoryImpl(remote);

  return PostsController(ref, repo);
});

