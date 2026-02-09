import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/post_model.dart';
import '../posts_controller.dart';
import 'post_edit_page.dart';

class PostDetailPage extends ConsumerStatefulWidget {
  const PostDetailPage({super.key, required this.postId});

  final int postId;

  @override
  ConsumerState<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends ConsumerState<PostDetailPage> {
  Post? _post;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final postsNotifier = ref.read(postsControllerProvider.notifier);
    final post = await postsNotifier.getPostById(widget.postId);
    if (!mounted) return;
    if (post == null) {
      setState(() {
        _error = ref.read(postsControllerProvider).error ?? 'Post not found';
        _isLoading = false;
      });
      return;
    }
    setState(() {
      _post = post;
      _isLoading = false;
    });
  }

  Future<void> _editPost() async {
    if (_post == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PostEditPage(post: _post),
      ),
    );
    if (!mounted) return;
    await _load();
  }

  Future<void> _deletePost() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete post'),
        content: const Text('Are you sure you want to delete this post?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final postsNotifier = ref.read(postsControllerProvider.notifier);
    await postsNotifier.deletePost(widget.postId);
    if (!mounted) return;
    final state = ref.read(postsControllerProvider);
    if (state.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error!)),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post details'),
        actions: [
          IconButton(
            onPressed: _editPost,
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            onPressed: _deletePost,
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : _post == null
                    ? const Center(child: Text('Post not found'))
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _post!.title,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Post ID: ${_post!.id}, User ID: ${_post!.userId}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 16),
                            Text(_post!.body),
                          ],
                        ),
                      ),
      ),
    );
  }
}

