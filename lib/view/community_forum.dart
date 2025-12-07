import 'package:ecotrack/model/usernamemodel.dart';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math';
import 'dart:io';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart'; // ADDED

import '../model/forum_post_points_model.dart';

// --- Data Models (Modified to ensure correct data retrieval) ---
// (unchanged... same as you provided)

class Comment {
  final String userName;
  final String userAvatarUrl;
  final String text;

  Comment({
    required this.userName,
    required this.userAvatarUrl,
    required this.text,
  });

  factory Comment.fromMap(Map<String, dynamic> data) {
    return Comment(
      userName: data['userName'] ?? 'Unknown User',
      userAvatarUrl:
          data['userAvatarUrl'] ??
          'https://placehold.co/150/CCCCCC/000000?text=NA',
      text: data['text'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'userName': userName, 'userAvatarUrl': userAvatarUrl, 'text': text};
  }
}

enum PostTag { trending, question, success, tip }

class ForumPost {
  final String id;
  final String userName;
  final String userAvatarUrl;
  final String timeAgo;
  final String content;
  final String? imageUrl;
  final PostTag tag;
  final int likes;
  final List<Comment> comments;
  final bool isLiked;
  final bool isLocalImage;
  final Timestamp postTime;
  final List<String> likedBy;
  final String authorUID;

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
    required this.isLiked,
    this.isLocalImage = false,
    required this.postTime,
    required this.likedBy,
    required this.authorUID,
  });

  ForumPost copyWith({
    String? id,
    String? userName,
    String? userAvatarUrl,
    String? timeAgo,
    String? content,
    String? imageUrl,
    PostTag? tag,
    int? likes,
    List<Comment>? comments,
    bool? isLiked,
    bool? isLocalImage,
    Timestamp? postTime,
    List<String>? likedBy,
    String? authorUID,
  }) {
    return ForumPost(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      userAvatarUrl: userAvatarUrl ?? this.userAvatarUrl,
      timeAgo: timeAgo ?? this.timeAgo,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      tag: tag ?? this.tag,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      isLiked: isLiked ?? this.isLiked,
      isLocalImage: isLocalImage ?? this.isLocalImage,
      postTime: postTime ?? this.postTime,
      likedBy: likedBy ?? this.likedBy,
      authorUID: authorUID ?? this.authorUID,
    );
  }

  factory ForumPost.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    List<String> likedBy = List<String>.from(data['likedBy'] ?? []);
    int totalLikes = likedBy.length;
    bool userHasLiked =
        currentUserId != null && likedBy.contains(currentUserId);

    PostTag tag;
    try {
      tag = PostTag.values.firstWhere(
        (e) =>
            e.toString().split('.').last ==
            (data['tag'] as String).toLowerCase(),
        orElse: () => PostTag.trending,
      );
    } catch (_) {
      tag = PostTag.trending;
    }

    List<Comment> comments =
        (data['comments'] as List<dynamic>?)
            ?.map((c) => Comment.fromMap(c as Map<String, dynamic>))
            .toList() ??
        [];

    Timestamp postTime = data['postTime'] as Timestamp? ?? Timestamp.now();

    String timeAgo = '';
    final duration = DateTime.now().difference(postTime.toDate());
    if (duration.inMinutes < 60) {
      timeAgo = '${duration.inMinutes} mins ago';
    } else if (duration.inHours < 24) {
      timeAgo = '${duration.inHours} hours ago';
    } else {
      timeAgo = '${duration.inDays} days ago';
    }

    final String postAuthorAvatar =
        data['userAvatarUrl'] ??
        'https://placehold.co/150/FFC0CB/000000?text=NA';

    return ForumPost(
      id: doc.id,
      userName: data['userName'] ?? "",
      userAvatarUrl: postAuthorAvatar,
      timeAgo: timeAgo,
      content: data['content'] ?? '',
      imageUrl: data['imageUrl'],
      tag: tag,
      likes: totalLikes,
      comments: comments,
      isLiked: userHasLiked,
      isLocalImage: false,
      postTime: postTime,
      likedBy: likedBy,
      authorUID: data['authorUID'] ?? '',
    );
  }

  Map<String, dynamic> toNewPostMap() {
    return {
      'userName': userName,
      'userAvatarUrl':
          userAvatarUrl,
      'content': content,
      'imageUrl': imageUrl,
      'tag': tag.name,
      'likedBy': [],
      'comments': [],
      'postTime': Timestamp.now(),
      'authorUID': authorUID,
    };
  }
}

// --- Bubble Model (Unchanged) ---
class Bubble {
  double x;
  double y;
  final double size;
  final double speed;
  final Color color;

  Bubble({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.color,
  });
}

// --- Main Screen Widget (Logic Updated for Profile Pic Retrieval) ---
class ForumScreen extends StatefulWidget {
  Usernamemodel usernamemodelObj;
  ForumScreen({super.key, required this.usernamemodelObj});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen>
    with TickerProviderStateMixin {
  final ForumPostPointsModel _pointsModel = ForumPostPointsModel();

  final Stream<QuerySnapshot> _postsStream =
      FirebaseFirestore.instance
          .collection('ecoforem')
          .orderBy('postTime', descending: true)
          .snapshots();

  PostTag _selectedTag = PostTag.trending;
  final TextEditingController _commentController = TextEditingController();
  final TextEditingController _postContentController = TextEditingController();

  late AnimationController _bubbleController;
  List<Bubble> _bubbles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _bubbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 50),
    )..addListener(() {
      setState(() {
        _updateBubbles();
      });
    });

    _initializeBubbles();
    _bubbleController.repeat();
  }

  @override
  void dispose() {
    _bubbleController.dispose();
    _commentController.dispose();
    _postContentController.dispose();
    super.dispose();
  }

  String _getCurrentUserUID() {
    return FirebaseAuth.instance.currentUser?.uid ?? '';
  }

  String _getCurrentUserName() {
    final user = FirebaseAuth.instance.currentUser;
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      return widget.usernamemodelObj.username ?? '';
    }
    if (user?.isAnonymous == true && user != null) {
      return widget.usernamemodelObj.username ?? '';
    }
    return widget.usernamemodelObj.username ?? '';
  }

  Future<String> _getCurrentUserAvatarUrl() async {
    final user = FirebaseAuth.instance.currentUser;
    final defaultAvatar =
        'https://placehold.co/150/CCCCCC/000000?text=${_getCurrentUserName().substring(0, min(2, _getCurrentUserName().length)).toUpperCase()}';

    if (user == null || user.email == null || user.email!.isEmpty) {
      final uidHash = FirebaseAuth.instance.currentUser?.uid.hashCode ?? 0;
      final colorCode = (uidHash % 0xFFFFFF).toRadixString(16).padLeft(6, '0');
      final initials =
          _getCurrentUserName()
              .substring(0, min(2, _getCurrentUserName().length))
              .toUpperCase();
      return 'https://placehold.co/150/$colorCode/FFFFFF?text=$initials';
    }

    final userEmail = user.email!.toLowerCase();

    try {
      final QuerySnapshot citizenSnapshot =
          await FirebaseFirestore.instance
              .collection('citizens')
              .where('email', isEqualTo: userEmail)
              .limit(1)
              .get();

      if (citizenSnapshot.docs.isNotEmpty) {
        final userData =
            citizenSnapshot.docs.first.data() as Map<String, dynamic>;
        final profilePicUrl = userData['profilePic'];

        if (profilePicUrl != null &&
            profilePicUrl is String &&
            profilePicUrl.isNotEmpty) {
          return profilePicUrl;
        }
      }
    } catch (e) {
      debugPrint('Error fetching profile picture: $e');
    }

    return user.photoURL ?? defaultAvatar;
  }

  void _initializeBubbles() {
    _bubbles = List.generate(15, (index) {
      return Bubble(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        size: _random.nextDouble() * 40 + 20,
        speed: _random.nextDouble() * 0.003 + 0.001,
        color: _getRandomBubbleColor(),
      );
    });
  }

  Color _getRandomBubbleColor() {
    final colors = [
      Colors.green.shade200.withOpacity(0.3),
      Colors.blue.shade200.withOpacity(0.3),
      Colors.teal.shade200.withOpacity(0.3),
      Colors.lightGreen.shade200.withOpacity(0.3),
    ];
    return colors[_random.nextInt(colors.length)];
  }

  void _updateBubbles() {
    for (var bubble in _bubbles) {
      bubble.y -= bubble.speed;
      if (bubble.y < -0.1) {
        bubble.y = 1.1;
        bubble.x = _random.nextDouble();
      }
    }
  }

  void _filterPosts(PostTag tag) {
    setState(() {
      _selectedTag = tag;
    });
  }

  void _deletePost(ForumPost post) async {
    if (post.authorUID != _getCurrentUserUID()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can only delete your own posts.')),
      );
      return;
    }

    try {
      if (post.imageUrl != null &&
          post.imageUrl!.contains('firebasestorage.googleapis.com')) {
        final ref = FirebaseStorage.instance.refFromURL(post.imageUrl!);
        await ref.delete();
      }

      await FirebaseFirestore.instance
          .collection('ecoforem')
          .doc(post.id)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Post deleted successfully.')),
      );
    } catch (e) {
      debugPrint('Error deleting post: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete post: ${e.toString()}')),
      );
    }
  }

  void _toggleLike(ForumPost post) async {
    final String? currentUserId = _getCurrentUserUID();
    if (currentUserId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to like a post.')),
      );
      return;
    }

    final docRef = FirebaseFirestore.instance
        .collection('ecoforem')
        .doc(post.id);

    try {
      if (post.isLiked) {
        await docRef.update({
          'likedBy': FieldValue.arrayRemove([currentUserId]),
        });
      } else {
        await docRef.update({
          'likedBy': FieldValue.arrayUnion([currentUserId]),
        });
      }
    } catch (e) {
      debugPrint('Error toggling like: $e');
    }
  }

  void _sharePost(ForumPost post) {
    final textToShare =
        'Check out this post from the Eco-Connect Forum:\n\n"${post.content}"\n- ${post.userName}';
    Share.share(textToShare);
  }

  void _addComment(ForumPost post, String text) async {
    if (text.trim().isEmpty) return;

    final String currentUserId = _getCurrentUserUID();
    if (currentUserId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to comment.')),
      );
      return;
    }

    final String userAvatarUrl = await _getCurrentUserAvatarUrl();

    final newComment = Comment(
      userName:
          _getCurrentUserName(),
      userAvatarUrl: userAvatarUrl,
      text: text.trim(),
    );

    _commentController.clear();

    try {
      final docRef = FirebaseFirestore.instance
          .collection('ecoforem')
          .doc(post.id);
      await docRef.update({
        'comments': FieldValue.arrayUnion([newComment.toMap()]),
      });
      Navigator.of(context).pop();
      _showComments(context, post);
    } catch (e) {
      debugPrint('Error adding comment: $e');
    }
  }

  void _createPost(PostTag tag, File? imageFile) async {
    if (_postContentController.text.trim().isEmpty) return;

    final String currentUserId = _getCurrentUserUID();
    if (currentUserId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to create a post.')),
      );
      return;
    }

    final String userAvatarUrl = await _getCurrentUserAvatarUrl();

    final initialPost = ForumPost(
      id: '',
      userName: _getCurrentUserName(),
      userAvatarUrl: userAvatarUrl,
      timeAgo: 'Just now',
      content: _postContentController.text.trim(),
      tag: tag,
      likes: 0,
      comments: [],
      isLiked: false,
      isLocalImage: false,
      imageUrl: null,
      postTime: Timestamp.now(),
      likedBy: [],
      authorUID: currentUserId,
    );

    String postContent = _postContentController.text.trim();
    _postContentController.clear();

    await _uploadImageAndCreatePost(initialPost, imageFile, postContent, tag);
  }

  Future<void> _uploadImageAndCreatePost(
    ForumPost initialPost,
    File? imageFile,
    String content,
    PostTag tag,
  ) async {
    String? imageUrl;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Center(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Creating your post...'),
                  ],
                ),
              ),
            ),
          ),
    );

    try {
      if (imageFile != null) {
        try {
          final fileName =
              '${DateTime.now().millisecondsSinceEpoch}_${initialPost.userName}.jpg';
          final storageRef = FirebaseStorage.instance
              .ref()
              .child('ecoforem_storage')
              .child(fileName);

          await storageRef.putFile(imageFile);
          imageUrl = await storageRef.getDownloadURL();
        } on FirebaseException catch (e) {
          debugPrint('Error uploading image to storage: $e');
          if (mounted) Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to upload image: ${e.message}')),
          );
          return;
        }
      }

      final finalPostMap =
          initialPost
              .copyWith(imageUrl: imageUrl, content: content, tag: tag)
              .toNewPostMap();

      await FirebaseFirestore.instance.collection('ecoforem').add(finalPostMap);
      print('✅ Post created successfully');

      final userEmail = FirebaseAuth.instance.currentUser?.email;
      if (userEmail != null && userEmail.isNotEmpty) {
        print('🎯 Awarding points for forum post...');
        bool pointsAwarded = await _pointsModel.addForumPostPoints(
          citizenEmail: userEmail,
        );

        if (mounted) {
          Navigator.pop(context);

          if (pointsAwarded) {
            _showPointsEarnedDialog();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Post created! (Points update failed)'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      } else {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Post created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error saving post to Firestore: $e');
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to save post.')));
      }
    }
  }

  void _showPointsEarnedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade400, Colors.teal.shade500],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.4),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 800),
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Transform.rotate(
                          angle: value * 0.2,
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.5),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.campaign_rounded,
                              size: 50,
                              color: Colors.green.shade600,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Post Created!',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TweenAnimationBuilder<int>(
                    tween: IntTween(
                      begin: 0,
                      end: ForumPostPointsModel.FORUM_POST_POINTS,
                    ),
                    duration: const Duration(milliseconds: 1000),
                    builder: (context, value, child) {
                      return Text(
                        '+$value',
                        style: const TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              blurRadius: 10.0,
                              color: Colors.black26,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const Text(
                    'Eco Points Earned!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.celebration,
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _pointsModel.getPointsMessage(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Keep sharing to earn more points!',
                          style: TextStyle(fontSize: 14, color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.green.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Awesome! 🎉',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  void _showComments(BuildContext context, ForumPost post) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return GlassmorphicContainer(
              blur: 20,
              borderRadius: 20,
              color: Colors.white.withOpacity(0.8),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Comments (${post.comments.length})',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color(0xFF14532D),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      controller: controller,
                      itemCount: post.comments.length,
                      itemBuilder: (context, index) {
                        final comment = post.comments[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: NetworkImage(
                              comment.userAvatarUrl,
                            ),
                          ),
                          title: Text(
                            comment.userName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF14532D),
                            ),
                          ),
                          subtitle: Text(
                            comment.text,
                            style: TextStyle(color: Colors.grey.shade800),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      left: 12.0,
                      right: 12.0,
                      top: 12.0,
                      bottom: MediaQuery.of(context).viewInsets.bottom + 12.0,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _commentController,
                            decoration: InputDecoration(
                              hintText: 'Add a comment...',
                              fillColor: Colors.white.withOpacity(0.5),
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onSubmitted: (value) => _addComment(post, value),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(
                            Icons.send,
                            color: Color(0xFF16A34A),
                          ),
                          onPressed:
                              () => _addComment(post, _commentController.text),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCreatePostDialog(BuildContext context) {
    PostTag selectedTag = PostTag.trending;
    File? dialogImageFile;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      pageBuilder: (context, animation1, animation2) => Container(),
      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (context, a1, a2, widget) {
        final curvedValue = Curves.easeInOut.transform(a1.value);
        return Transform.scale(
          scale: curvedValue,
          child: Opacity(
            opacity: curvedValue,
            child: StatefulBuilder(
              builder: (context, setStateDialog) {
                Future<void> pickImage(bool fromCamera) async {
                  final ImagePicker picker = ImagePicker();
                  final XFile? pickedFile = await picker.pickImage(
                    source:
                        fromCamera ? ImageSource.camera : ImageSource.gallery,
                    imageQuality: 70,
                  );

                  if (pickedFile != null) {
                    setStateDialog(() {
                      dialogImageFile = File(pickedFile.path);
                    });
                  }
                }

                return Dialog(
                  backgroundColor: Colors.transparent,
                  child: GlassmorphicContainer(
                    blur: 20,
                    borderRadius: 20,
                    color: Colors.white.withOpacity(0.8),
                    child: SingleChildScrollView(
                      child: Padding(
                        // FIX: Add bottom padding that respects keyboard inset to prevent overflow
                        padding: EdgeInsets.fromLTRB(
                          24,
                          24,
                          24,
                          MediaQuery.of(context).viewInsets.bottom + 24,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Create Post',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF14532D),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Color(0xFF14532D),
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            TextField(
                              controller: _postContentController,
                              maxLines: 5,
                              decoration: InputDecoration(
                                hintText: 'What\'s on your mind, eco-warrior?',
                                hintStyle: TextStyle(
                                  color: Colors.green.shade800.withOpacity(0.7),
                                ),
                                filled: true,
                                fillColor: Colors.green.withOpacity(0.1),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (dialogImageFile != null)
                              Stack(
                                alignment: Alignment.topRight,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.file(
                                      dialogImageFile!,
                                      width: double.infinity,
                                      height: 180.h, // made responsive
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap:
                                        () => setStateDialog(
                                          () => dialogImageFile = null,
                                        ),
                                    child: Container(
                                      margin: const EdgeInsets.all(8),
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.6),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.green.withOpacity(0.2),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _buildImagePickerOption(
                                      icon: Icons.camera_alt_outlined,
                                      label: 'Camera',
                                      onTap: () => pickImage(true),
                                    ),
                                    _buildImagePickerOption(
                                      icon: Icons.photo_library_outlined,
                                      label: 'Gallery',
                                      onTap: () => pickImage(false),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 20),
                            const Text(
                              'Select Tag',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF14532D),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children:
                                  PostTag.values.map((tag) {
                                    return _buildTagOption(
                                      tag.name[0].toUpperCase() +
                                          tag.name.substring(1),
                                      _getTagIcon(tag),
                                      tag,
                                      selectedTag,
                                      (newTag) => setStateDialog(
                                        () => selectedTag = newTag,
                                      ),
                                    );
                                  }).toList(),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.send_rounded, size: 18),
                                label: const Text('Post'),
                                onPressed: () {
                                  _createPost(selectedTag, dialogImageFile);
                                  Navigator.pop(context);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF22C55E),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildImagePickerOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF14532D), size: 28),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Color(0xFF14532D))),
          ],
        ),
      ),
    );
  }

  IconData _getTagIcon(PostTag tag) {
    switch (tag) {
      case PostTag.trending:
        return Icons.local_fire_department;
      case PostTag.question:
        return Icons.help_outline;
      case PostTag.success:
        return Icons.check_circle_outline;
      case PostTag.tip:
        return Icons.lightbulb_outline;
      default:
        return Icons.tag;
    }
  }

  Widget _buildTagOption(
    String label,
    IconData icon,
    PostTag tag,
    PostTag selectedTag,
    Function(PostTag) onSelect,
  ) {
    final isSelected = tag == selectedTag;
    return ChoiceChip(
      label: Text(label),
      avatar: Icon(
        icon,
        color: isSelected ? Colors.white : const Color(0xFF14532D),
      ),
      selected: isSelected,
      onSelected: (bool selected) {
        if (selected) {
          onSelect(tag);
        }
      },
      backgroundColor: Colors.green.withOpacity(0.1),
      selectedColor: const Color(0xFF22C55E),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFF14532D),
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color:
              isSelected
                  ? const Color(0xFF22C55E)
                  : Colors.grey.withOpacity(0.2),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Wrap the screen in ScreenUtilInit so .h/.w/.sp are available here
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      builder: (context, child) {
        return Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showCreatePostDialog(context),
            backgroundColor: const Color(0xFF22C55E),
            child: const Icon(Icons.add, color: Colors.white, size: 30),
          ),
          body: Stack(
            children: [
              _buildDecorativeBackground(context),
              SafeArea(
                child: Column(
                  children: [
                    _buildHeader(),
                    _buildFilterChips(),
                    const SizedBox(height: 16),
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: _postsStream,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF16A34A),
                              ),
                            );
                          }

                          if (snapshot.hasError) {
                            return Center(
                              child: Text(
                                'Error: ${snapshot.error}',
                                style: const TextStyle(color: Colors.red),
                              ),
                            );
                          }

                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return const Center(
                              child: Text(
                                'No posts found. Start the conversation!',
                                style: TextStyle(color: Color(0xFF14532D)),
                              ),
                            );
                          }

                          final allPosts =
                              snapshot.data!.docs
                                  .map((doc) => ForumPost.fromFirestore(doc))
                                  .toList();

                          final filteredPosts =
                              allPosts
                                  .where((post) => post.tag == _selectedTag)
                                  .toList();

                          if (filteredPosts.isEmpty) {
                            return Center(
                              child: Text(
                                'No ${_selectedTag.name} posts yet.',
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            itemCount: filteredPosts.length + 1,
                            itemBuilder: (context, index) {
                              if (index == filteredPosts.length) {
                                return const SizedBox(height: 80);
                              }
                              final post = filteredPosts[index];
                              return PostCard(
                                post: post,
                                onLike: () => _toggleLike(post),
                                onShare: () => _sharePost(post),
                                onComment: () => _showComments(context, post),
                                onDelete:
                                    () => _deletePost(post),
                                currentUserId:
                                    _getCurrentUserUID(),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDecorativeBackground(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.fromARGB(255, 169, 231, 187),
                Color.fromARGB(255, 225, 230, 226),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        CustomPaint(
          size: size,
          painter: BubblePainter(bubbles: _bubbles, screenSize: size),
        ),
        Positioned(
          top: -100,
          left: -100,
          child: Container(
            height: 300,
            width: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.green.shade200.withOpacity(1.0),
                  Colors.green.shade200.withOpacity(0.9),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -150,
          right: -150,
          child: Container(
            height: 400,
            width: 400,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.lightBlue.shade200.withOpacity(1.0),
                  Colors.lightBlue.shade200.withOpacity(0.3),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildHeaderIcon(Icons.people_alt_rounded),
              const SizedBox(width: 16),
              _buildHeaderIcon(Icons.eco_rounded),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Eco-Connect Forum',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14532D),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Share ideas, ask questions, connect with citizens',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderIcon(IconData icon) {
    return GlassmorphicContainer(
      blur: 10,
      borderRadius: 50,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Icon(icon, color: const Color(0xFF16A34A), size: 28),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FilterChipButton(
            label: 'Trending',
            icon: Icons.local_fire_department,
            isSelected: _selectedTag == PostTag.trending,
            onPressed: () => _filterPosts(PostTag.trending),
          ),
          const SizedBox(width: 8),
          FilterChipButton(
            label: 'Questions',
            icon: Icons.help_outline,
            isSelected: _selectedTag == PostTag.question,
            onPressed: () => _filterPosts(PostTag.question),
          ),
          const SizedBox(width: 8),
          FilterChipButton(
            label: 'Success',
            icon: Icons.check_circle_outline,
            isSelected: _selectedTag == PostTag.success,
            onPressed: () => _filterPosts(PostTag.success),
          ),
          const SizedBox(width: 8),
          FilterChipButton(
            label: 'Tips',
            icon: Icons.lightbulb_outline,
            isSelected: _selectedTag == PostTag.tip,
            onPressed: () => _filterPosts(PostTag.tip),
          ),
        ],
      ),
    );
  }
}

// --- Bubble Painter (Unchanged) ---
class BubblePainter extends CustomPainter {
  final List<Bubble> bubbles;
  final Size screenSize;

  BubblePainter({required this.bubbles, required this.screenSize});

  @override
  void paint(Canvas canvas, Size size) {
    for (var bubble in bubbles) {
      final paint =
          Paint()
            ..color = bubble.color
            ..style = PaintingStyle.fill;

      final center = Offset(
        bubble.x * screenSize.width,
        bubble.y * screenSize.height,
      );

      canvas.drawCircle(center, bubble.size / 2, paint);

      final highlightPaint =
          Paint()
            ..color = Colors.white.withOpacity(0.4)
            ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(center.dx - bubble.size / 6, center.dy - bubble.size / 6),
        bubble.size / 6,
        highlightPaint,
      );
    }
  }

  @override
  bool shouldRepaint(BubblePainter oldDelegate) => true;
}

// --- Reusable Widgets ---

class GlassmorphicContainer extends StatelessWidget {
  final double blur;
  final double borderRadius;
  final Widget child;
  final Color color;

  const GlassmorphicContainer({
    super.key,
    required this.blur,
    required this.borderRadius,
    required this.child,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.7), color.withOpacity(0.45)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: Colors.white.withOpacity(0.5),
              width: 1.5,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class PostCard extends StatelessWidget {
  final ForumPost post;
  final VoidCallback onLike;
  final VoidCallback onShare;
  final VoidCallback onComment;
  final VoidCallback onDelete;
  final String currentUserId;

  const PostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onShare,
    required this.onComment,
    required this.onDelete,
    required this.currentUserId,
  });

  Widget _imageWidget() {
    if (post.imageUrl == null) {
      return const SizedBox.shrink();
    }

    final image = NetworkImage(post.imageUrl!);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image(
        image: image,
        fit: BoxFit.cover,
        width: double.infinity,
        height: 200,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            height: 200,
            color: Colors.grey.shade200,
            child: Center(
              child: CircularProgressIndicator(
                value:
                    loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
              ),
            ),
          );
        },
        errorBuilder:
            (context, error, stackTrace) => Container(
              height: 200,
              color: Colors.red.shade100,
              child: const Center(child: Text('Image Load Failed')),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAuthor =
        post.authorUID == currentUserId && currentUserId.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: GlassmorphicContainer(
        blur: 15,
        borderRadius: 16,
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPostHeader(isAuthor),
              const SizedBox(height: 12),
              Text(
                post.content,
                style: const TextStyle(fontSize: 15, color: Color(0xFF14532D)),
              ),
              if (post.imageUrl != null) ...[
                const SizedBox(height: 12),
                _imageWidget(),
              ],
              const SizedBox(height: 12),
              _buildPostFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPostHeader(bool isAuthor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundImage: NetworkImage(post.userAvatarUrl),
          radius: 22,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                post.userName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF14532D),
                ),
              ),
              Text(
                post.timeAgo,
                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
              ),
            ],
          ),
        ),
        _buildTagChip(),
        if (isAuthor)
          IconButton(
            icon: Icon(
              Icons.delete_outline,
              color: Colors.red.shade400,
              size: 20,
            ),
            onPressed: onDelete,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
      ],
    );
  }

  Widget _buildPostFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            _buildFooterIcon(
              post.isLiked ? Icons.favorite : Icons.favorite_border,
              post.likes,
              onTap: onLike,
              color: post.isLiked ? Colors.red : Colors.grey.shade700,
            ),
            const SizedBox(width: 20),
            _buildFooterIcon(
              Icons.chat_bubble_outline_rounded,
              post.comments.length,
              onTap: onComment,
            ),
            const SizedBox(width: 160),
            IconButton(
              icon: Icon(Icons.share_outlined, color: Colors.grey.shade700),
              onPressed: onShare,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFooterIcon(
    IconData icon,
    int count, {
    VoidCallback? onTap,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: color ?? Colors.grey.shade700),
          const SizedBox(width: 6),
          Text('$count', style: TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }

  Widget _buildTagChip() {
    Color color;
    IconData icon;
    String label;

    switch (post.tag) {
      case PostTag.trending:
        color = Colors.red.shade100;
        icon = Icons.local_fire_department;
        label = 'Trending';
        break;
      case PostTag.question:
        color = Colors.blue.shade100;
        icon = Icons.help;
        label = 'Question';
        break;
      case PostTag.success:
        color = Colors.green.shade100;
        icon = Icons.check_circle;
        label = 'Success';
        break;
      case PostTag.tip:
        color = Colors.orange.shade100;
        icon = Icons.lightbulb;
        label = 'Tip';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.black87),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class FilterChipButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onPressed;

  const FilterChipButton({
    super.key,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: GlassmorphicContainer(
        blur: 10,
        borderRadius: 20,
        color: isSelected ? Colors.green.shade200 : Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(
                icon,
                color:
                    isSelected ? Colors.green.shade900 : Colors.grey.shade700,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color:
                      isSelected ? Colors.green.shade900 : Colors.grey.shade800,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
