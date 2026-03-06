import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/models/post_model.dart';
import '../utils/time_formatter.dart';
import '../screens/profile_screen.dart';
import 'video_player_widget.dart';
import '../controllers/post_controller.dart';

class PostCardWidget extends StatelessWidget {
  final PostModel post;
  final VoidCallback onLikeToggle;
  final VoidCallback onDelete;
  final PostController _postController = Get.find<PostController>();

  PostCardWidget({
    Key? key,
    required this.post,
    required this.onLikeToggle,
    required this.onDelete,
  }) : super(key: key);

  void _showCommentsDialog(BuildContext context) {
    final TextEditingController _commentController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text('Comments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Divider(),
              Expanded(
                child: Obx(() {
                  final currentPost = _postController.posts.firstWhere((p) => p.id == post.id);
                  if (currentPost.comments.isEmpty) {
                    return Center(child: Text('No comments yet.', style: TextStyle(color: Colors.grey.shade600)));
                  }
                  return ListView.builder(
                    itemCount: currentPost.comments.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: const CircleAvatar(
                          radius: 15,
                          backgroundImage: AssetImage('assets/profile.jpg'),
                        ),
                        title: RichText(
                          text: TextSpan(
                            style: const TextStyle(color: Colors.black, fontSize: 14),
                            children: [
                              const TextSpan(text: 'akash_mahapatra ', style: TextStyle(fontWeight: FontWeight.bold)),
                              TextSpan(text: currentPost.comments[index]),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
              Container(
                margin: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                child: TextField(
                  controller: _commentController,
                  decoration: InputDecoration(
                    hintText: 'Add a comment...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.send, color: Color(0xFF0095F6)),
                      onPressed: () {
                        if (_commentController.text.trim().isNotEmpty) {
                          _postController.addComment(post.id, _commentController.text.trim());
                          _commentController.clear();
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showShareDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text('Share', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _shareIcon(Icons.link, 'Copy Link', Colors.grey),
                  _shareIcon(Icons.message, 'Message', const Color(0xFF0095F6)),
                  _shareIcon(Icons.alternate_email, 'Mention', Colors.orange),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  Widget _shareIcon(IconData icon, String label, Color color) {
    return Column(
      children: [
        CircleAvatar(radius: 30, backgroundColor: color.withOpacity(0.2), child: Icon(icon, color: color, size: 30)),
        const SizedBox(height: 8),
        Text(label),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 0),
      decoration: BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, color: Colors.grey.shade200),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Get.to(() => const ProfileScreen()),
                  child: const CircleAvatar(
                    radius: 18,
                    backgroundImage: AssetImage('assets/profile.jpg'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => Get.to(() => const ProfileScreen()),
                        child: const Text(
                          'akash_mahapatra',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            TimeFormatter.formatTimeFromTimestamp(post.createdAt),
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                          ),
                          const SizedBox(width: 5),
                          const Text('•', style: TextStyle(color: Colors.grey, fontSize: 10)),
                          const SizedBox(width: 5),
                          Icon(
                            post.visibility == 'Public' ? Icons.public : 
                            post.visibility == 'Friends' ? Icons.group : Icons.lock,
                            size: 12,
                            color: Colors.grey.shade600,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () {
                    // Show delete option
                    showModalBottomSheet(
                      context: context,
                      builder: (_) => SafeArea(
                        child: Wrap(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.delete, color: Color(0xFFFF3040)),
                              title: const Text('Delete Post', style: TextStyle(color: Color(0xFFFF3040))),
                              onTap: () {
                                Navigator.pop(context);
                                onDelete();
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
            const SizedBox(height: 10),
            
            // Content removed from here because in Instagram it goes below the icons
            
            // Media
            if (post.mediaPaths.isNotEmpty)
              SizedBox(
                height: MediaQuery.of(context).size.width,
                child: PageView.builder(
                  itemCount: post.mediaPaths.length,
                  itemBuilder: (context, index) {
                    final isVideo = post.mediaPaths[index].endsWith('.mp4') || post.mediaPaths[index].endsWith('.mov');
                    return Container(
                      width: MediaQuery.of(context).size.width,
                      color: isVideo ? Colors.black : Colors.white,
                      child: isVideo
                          ? VideoPlayerWidget(videoPath: post.mediaPaths[index])
                          : Image.file(
                              File(post.mediaPaths[index]),
                              fit: BoxFit.cover,
                            ),
                    );
                  },
                ),
              ),
              
            const SizedBox(height: 10),
            
            // Actions
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    post.likes > 0 ? Icons.favorite : Icons.favorite_border,
                    color: post.likes > 0 ? const Color(0xFFFF3040) : Colors.black87,
                    size: 28,
                  ),
                  onPressed: onLikeToggle,
                ),
                IconButton(
                   icon: const Icon(Icons.chat_bubble_outline, color: Colors.black87, size: 26),
                   onPressed: () => _showCommentsDialog(context),
                ),
                IconButton(
                   icon: const Icon(Icons.send_outlined, color: Colors.black87, size: 26),
                   onPressed: () => _showShareDialog(context),
                ),
                const Spacer(),
                IconButton(
                   icon: const Icon(Icons.bookmark_border, color: Colors.black87, size: 28),
                   onPressed: () {},
                ),
              ],
            ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Text(
                  '${post.likes} likes',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            if (post.content.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Colors.black, fontSize: 14, height: 1.2),
                    children: [
                      const TextSpan(text: 'akash_mahapatra ', style: TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: post.content),
                    ],
                  ),
                ),
              ),
            if (post.comments.isNotEmpty || true) // Show it anyway as a placeholder if empty but for this app we show it
              Padding(
                 padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                 child: GestureDetector(
                   onTap: () => _showCommentsDialog(context),
                   child: Text(
                      post.comments.isEmpty ? 'Add a comment...' : 'View all ${post.comments.length} comments', 
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                   ),
                 ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      );
  }
}
