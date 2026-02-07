import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/auth_controller.dart';
import '../posts_controller.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../auth/presentation/pages/profile_page.dart';
import 'post_detail_page.dart';
import 'post_edit_page.dart';

class PostsPage extends ConsumerStatefulWidget {
  const PostsPage({super.key});

  @override
  ConsumerState<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends ConsumerState<PostsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(postsControllerProvider.notifier).loadAllPosts(),
    );
  }

  void _logout() {
    ref.read(authControllerProvider.notifier).logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProfilePage()),
    );
  }

  void _addPost() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const PostEditPage(),
      ),
    );
  }

  Future<void> _filterByMyPosts() async {
    await ref.read(postsControllerProvider.notifier).loadPostsByCurrentUser();
  }

  Future<void> _reloadAll() async {
    await ref.read(postsControllerProvider.notifier).loadAllPosts();
  }

  @override
  Widget build(BuildContext context) {
    final postsState = ref.watch(postsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
        actions: [
          IconButton(
            onPressed: _filterByMyPosts,
            tooltip: 'My posts',
            icon: const Icon(Icons.person_search),
          ),
          IconButton(
            onPressed: _openProfile,
            icon: const Icon(Icons.account_circle),
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reloadAll,
        child: Builder(
          builder: (context) {
            if (postsState.isLoading && postsState.posts.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (postsState.error != null && postsState.posts.isEmpty) {
              return Center(child: Text(postsState.error!));
            }
            if (postsState.posts.isEmpty) {
              return const Center(child: Text('No posts'));
            }
            return ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: postsState.posts.length,
              separatorBuilder: (_, __) => const Divider(height: 0),
              itemBuilder: (context, index) {
                final post = postsState.posts[index];
                return ListTile(
                  title: Text(post.title),
                  subtitle: Text(
                    post.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PostDetailPage(postId: post.id),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addPost,
        child: const Icon(Icons.add),
      ),
    );
  }
}

