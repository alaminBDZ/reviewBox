import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_service.dart';
import '../../../core/services/session_service.dart';
import '../../../shared/widgets/fb_reaction_picker.dart';

class CommentReply {
  final String id;
  final String name;
  String text;
  final String time;
  int likeCount;
  bool isLiked;

  CommentReply({
    String? id,
    required this.name,
    required this.text,
    required this.time,
    this.likeCount = 0,
    this.isLiked = false,
  }) : id = id ?? 'r_${DateTime.now().millisecondsSinceEpoch}';
}

class Comment {
  final String id;
  final String name;
  String text;
  final String time;
  int likeCount;
  bool isLiked;
  FbReactionType reaction;
  final List<CommentReply> replies;

  Comment({
    String? id,
    required this.name,
    required this.text,
    required this.time,
    this.likeCount = 0,
    this.isLiked = false,
    this.reaction = FbReactionType.none,
    List<CommentReply>? replies,
  })  : id = id ?? 'c_${DateTime.now().millisecondsSinceEpoch}',
        replies = replies ?? [];
}

/// Opens as a draggable bottom sheet. Pass in a title (review name) and
/// starting comments; the sheet manages its own text field + list state.
Future<void> showCommentSheet(
  BuildContext context, {
  required String reviewTitle,
  required List<Comment> initialComments,
  String? reviewId,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CommentSheet(
      reviewTitle: reviewTitle,
      initialComments: initialComments,
      reviewId: reviewId,
    ),
  );
}

class _CommentSheet extends StatefulWidget {
  final String reviewTitle;
  final List<Comment> initialComments;
  final String? reviewId;

  const _CommentSheet({
    required this.reviewTitle,
    required this.initialComments,
    this.reviewId,
  });

  @override
  State<_CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<_CommentSheet> {
  // Use the caller's list directly so comments added, edited, or deleted here
  // are still visible (and correctly counted) when the sheet is closed.
  late final List<Comment> _comments = widget.initialComments;
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Comment? _replyingTo;

  String _currentUserName = 'You';
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _loadUserPermissions();
  }

  Future<void> _loadUserPermissions() async {
    final name = await SessionService.getCurrentUserName();
    final admin = await SessionService.isAdmin();
    if (mounted) {
      setState(() {
        _currentUserName = name;
        _isAdmin = admin;
      });
    }
  }

  void _post() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    if (_replyingTo != null) {
      // Add nested reply to target comment
      setState(() {
        _replyingTo!.replies.add(
          CommentReply(
            name: _currentUserName,
            text: text,
            time: 'Just now',
          ),
        );
        _replyingTo = null;
      });
    } else {
      // Add root comment
      setState(() {
        _comments.insert(
          0,
          Comment(
            id: 'c_${DateTime.now().millisecondsSinceEpoch}',
            name: _currentUserName,
            text: text,
            time: 'Just now',
          ),
        );
      });
    }

    _controller.clear();
    _focusNode.unfocus();

    // Persist comment permanently to Render backend server & MongoDB Atlas
    if (widget.reviewId != null && widget.reviewId!.isNotEmpty) {
      ApiService.addComment(
        reviewId: widget.reviewId!,
        text: text,
        name: _currentUserName,
      );
    }
  }

  void _editComment(Comment comment, String newText) {
    final isOwner = comment.name == 'You' ||
        (_currentUserName.isNotEmpty && comment.name.trim().toLowerCase() == _currentUserName.trim().toLowerCase());

    if (!isOwner && !_isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Forbidden: You can only edit your own comments unless you are an admin.')),
      );
      return;
    }

    setState(() {
      comment.text = newText;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Comment updated successfully!')),
    );
  }

  void _deleteComment(Comment comment) {
    final isOwner = comment.name == 'You' ||
        (_currentUserName.isNotEmpty && comment.name.trim().toLowerCase() == _currentUserName.trim().toLowerCase());

    if (!isOwner && !_isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Forbidden: You can only delete your own comments unless you are an admin.')),
      );
      return;
    }

    setState(() {
      _comments.removeWhere((c) => c.id == comment.id);
    });

    if (widget.reviewId != null && widget.reviewId!.isNotEmpty) {
      ApiService.deleteComment(
        reviewId: widget.reviewId!,
        commentId: comment.id,
        userName: _currentUserName,
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Comment deleted!')),
    );
  }

  void _startReply(Comment comment) {
    setState(() {
      _replyingTo = comment;
    });
    _focusNode.requestFocus();
  }

  void _cancelReply() {
    setState(() {
      _replyingTo = null;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withValues(alpha: 0.88),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                  width: 1.2,
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: theme.dividerColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.reviewTitle,
                            style: theme.textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${_comments.length} comments',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: _comments.isEmpty
                        ? Center(
                            child: Text(
                              'No comments yet. Be the first!',
                              style: theme.textTheme.bodyMedium,
                            ),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            padding: const EdgeInsets.all(18),
                            itemCount: _comments.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 18),
                            itemBuilder: (_, i) => _CommentTile(
                              comment: _comments[i],
                              currentUserName: _currentUserName,
                              isAdmin: _isAdmin,
                              onEdit: (text) => _editComment(_comments[i], text),
                              onDelete: () => _deleteComment(_comments[i]),
                              onReply: () => _startReply(_comments[i]),
                            ),
                          ),
                  ),
                  const Divider(height: 1),

                  // REPLYING TO BANNER
                  if (_replyingTo != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      color: AppColors.primary.withValues(alpha: 0.12),
                      child: Row(
                        children: [
                          const Icon(Icons.reply_rounded, size: 16, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Replying to @${_replyingTo!.name}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _cancelReply,
                            child: const Icon(Icons.close_rounded, size: 18, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),

                  Padding(
                    padding: EdgeInsets.fromLTRB(16, 10, 16, 12 + bottomInset),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.primary,
                          child: Icon(Icons.person, color: Colors.white, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _post(),
                            decoration: InputDecoration(
                              hintText: _replyingTo != null
                                  ? 'Write a reply to ${_replyingTo!.name}...'
                                  : 'Write a comment...',
                              filled: true,
                              fillColor: theme.scaffoldBackgroundColor,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _post,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: const BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_upward_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CommentTile extends StatefulWidget {
  final Comment comment;
  final String currentUserName;
  final bool isAdmin;
  final ValueChanged<String> onEdit;
  final VoidCallback onDelete;
  final VoidCallback onReply;

  const _CommentTile({
    required this.comment,
    required this.currentUserName,
    required this.isAdmin,
    required this.onEdit,
    required this.onDelete,
    required this.onReply,
  });

  @override
  State<_CommentTile> createState() => _CommentTileState();
}

class _CommentTileState extends State<_CommentTile> {
  bool get isMyComment {
    if (widget.comment.name == 'You') return true;
    if (widget.currentUserName.isEmpty) return false;
    return widget.comment.name.trim().toLowerCase() == widget.currentUserName.trim().toLowerCase();
  }

  bool get canModify => isMyComment || widget.isAdmin;

  void _toggleReaction(FbReactionType type) {
    setState(() {
      if (widget.comment.reaction == type) {
        widget.comment.reaction = FbReactionType.none;
        widget.comment.isLiked = false;
        if (widget.comment.likeCount > 0) widget.comment.likeCount--;
      } else {
        if (widget.comment.reaction == FbReactionType.none) {
          widget.comment.likeCount++;
        }
        widget.comment.reaction = type;
        widget.comment.isLiked = true;
      }
    });
  }

  void _showEditDialog(BuildContext context) {
    final editCtrl = TextEditingController(text: widget.comment.text);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Comment'),
          content: TextField(
            controller: editCtrl,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Update your comment...'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (editCtrl.text.trim().isNotEmpty) {
                  widget.onEdit(editCtrl.text.trim());
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Comment?'),
          content: const Text('Are you sure you want to delete this comment?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                widget.onDelete();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = widget.comment;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              child: Text(
                c.name.isNotEmpty ? c.name[0].toUpperCase() : '?',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(c.name, style: theme.textTheme.titleMedium),
                      const SizedBox(width: 8),
                      Text(
                        c.time,
                        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                      const Spacer(),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_horiz_rounded, size: 18, color: Colors.grey),
                        onSelected: (value) {
                          if (value == 'edit') {
                            _showEditDialog(context);
                          } else if (value == 'delete') {
                            _confirmDelete(context);
                          } else if (value == 'report') {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Comment reported.')),
                            );
                          }
                        },
                        itemBuilder: (context) => [
                          if (canModify) ...[
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  const Icon(Icons.edit_outlined, size: 18),
                                  const SizedBox(width: 8),
                                  Text(widget.isAdmin && !isMyComment ? 'Edit (Admin)' : 'Edit Comment'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                                  const SizedBox(width: 8),
                                  Text(
                                    widget.isAdmin && !isMyComment ? 'Delete (Admin)' : 'Delete Comment',
                                    style: const TextStyle(color: AppColors.error),
                                  ),
                                ],
                              ),
                            ),
                          ] else ...[
                            const PopupMenuItem(
                              value: 'report',
                              child: Row(
                                children: [
                                  Icon(Icons.flag_outlined, size: 18),
                                  SizedBox(width: 8),
                                  Text('Report Comment'),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(c.text, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 8),

                  // COMMENT REACTION & REPLY ACTION ROW
                  Row(
                    children: [
                      // Like / React Button
                      GestureDetector(
                        onTap: () => _toggleReaction(FbReactionType.like),
                        child: Row(
                          children: [
                            Icon(
                              c.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              size: 16,
                              color: c.isLiked ? AppColors.error : Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              c.likeCount > 0 ? '${c.likeCount}' : 'Like',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: c.isLiked ? AppColors.error : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 18),

                      // Reply Button
                      GestureDetector(
                        onTap: widget.onReply,
                        child: const Row(
                          children: [
                            Icon(Icons.reply_rounded, size: 16, color: Colors.grey),
                            SizedBox(width: 4),
                            Text(
                              'Reply',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),

        // NESTED REPLIES LIST
        if (c.replies.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 42, top: 10),
            child: Column(
              children: c.replies.map((r) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: AppColors.secondary.withValues(alpha: 0.18),
                        child: Text(
                          r.name[0].toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.secondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  r.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  r.time,
                                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(r.text, style: const TextStyle(fontSize: 13)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      if (r.isLiked) {
                                        r.isLiked = false;
                                        if (r.likeCount > 0) r.likeCount--;
                                      } else {
                                        r.isLiked = true;
                                        r.likeCount++;
                                      }
                                    });
                                  },
                                  child: Row(
                                    children: [
                                      Icon(
                                        r.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                        size: 13,
                                        color: r.isLiked ? AppColors.error : Colors.grey,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        r.likeCount > 0 ? '${r.likeCount}' : 'Like',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: r.isLiked ? AppColors.error : Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                GestureDetector(
                                  onTap: widget.onReply,
                                  child: const Row(
                                    children: [
                                      Icon(Icons.reply_rounded, size: 13, color: Colors.grey),
                                      SizedBox(width: 3),
                                      Text(
                                        'Reply',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
