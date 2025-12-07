import '../view/community_forum.dart';

class Comment {
  final String userName;
  final String userAvatarUrl;
  final String text;

  Comment({
    required this.userName,
    required this.userAvatarUrl,
    required this.text,
  });
}

class ForumPost {
  final String id;
  final String userName;
  final String userAvatarUrl;
  final String timeAgo;
  final String content;
  final String? imageUrl;
  final PostTag tag;
  int likes;
  List<Comment> comments;
  bool isLiked;
  final bool isLocalImage;

  ForumPost({
    required this.id,
    required this.userName,
    required this.userAvatarUrl,
    required this.timeAgo,
    required this.content,
    this.imageUrl,
    required this.tag,
    required this.likes,
    required this.comments,
    this.isLiked = false, // Default to not liked
    this.isLocalImage = false,
  });
}
