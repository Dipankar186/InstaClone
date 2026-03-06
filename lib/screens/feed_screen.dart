import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/post_controller.dart';
import '../widgets/post_card_widget.dart';
import 'create_post_screen.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({Key? key}) : super(key: key);

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final PostController _postController = Get.put(PostController());
  int _selectedIndex = 0;

  Widget _buildFeed() {
    return Obx(() {
      if (_postController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      
      if (_postController.posts.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.photo_library_outlined, size: 80, color: Colors.grey.shade400),
              const SizedBox(height: 10),
              Text(
                'No posts yet',
                style: TextStyle(fontSize: 20, color: Colors.grey.shade600),
              ),
              TextButton(
                onPressed: () => Get.to(() => const CreatePostScreen()),
                child: const Text('Create your first post', style: TextStyle(color: Color(0xFF0095F6))),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () async => await _postController.loadPosts(),
        child: ListView.builder(
          itemCount: _postController.posts.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) return _buildStories();
            
            final post = _postController.posts[index - 1];
            return PostCardWidget(
              post: post,
              onLikeToggle: () {
                _postController.toggleLike(post.id);
              },
              onDelete: () {
                _postController.deletePost(post.id);
              },
            );
          },
        ),
      );
    });
  }

  Widget _buildStories() {
    return Container(
      height: 110,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 8,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                children: [
                  Stack(
                    children: [
                      const CircleAvatar(
                        radius: 32,
                        backgroundImage: AssetImage('assets/profile.jpg'),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: const CircleAvatar(
                            radius: 10,
                            backgroundColor: Color(0xFF0095F6),
                            child: Icon(Icons.add, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  const Text('Your Story', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF833AB4), Color(0xFFF11712), Color(0xFFFFCC33)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                  ),
                  child: Container(
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    padding: const EdgeInsets.all(2),
                    child: CircleAvatar(
                      radius: 30,
                      backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=${index + 10}'),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text('user_$index', style: const TextStyle(fontSize: 12)),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _screens = [
      _buildFeed(),
      const Center(child: Text('Search Screen', style: TextStyle(fontSize: 24))),
      const Center(child: Text('Reels Screen', style: TextStyle(fontSize: 24))),
      const Center(child: Text('Shop Screen', style: TextStyle(fontSize: 24))),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _selectedIndex == 0 ? AppBar(
        title: const Text('Instagram', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 24, fontFamily: 'serif')),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box_outlined, color: Colors.black, size: 28),
            onPressed: () => Get.to(() => const CreatePostScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.black, size: 28),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.message_outlined, color: Colors.black, size: 28),
            onPressed: () => Get.to(() => const ChatScreen()),
          ),
        ],
      ) : null,
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.ondemand_video), label: 'Reels'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), label: 'Shop'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
