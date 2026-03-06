import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/post_controller.dart';
import '../widgets/media_preview_widget.dart';
import '../widgets/visibility_dropdown.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({Key? key}) : super(key: key);

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _textController = TextEditingController();
  final PostController _postController = Get.find<PostController>();
  final ImagePicker _picker = ImagePicker();

  var mediaPaths = <String>[].obs;
  var selectedVisibility = 'Public'.obs;
  var isPostEnabled = false.obs;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_validatePost);
  }

  void _validatePost() {
    isPostEnabled.value = _textController.text.trim().isNotEmpty || mediaPaths.isNotEmpty;
  }

  Future<void> _pickMedia() async {
    try {
      final List<XFile> pickedFiles = await _picker.pickMultipleMedia();
      if (pickedFiles.isNotEmpty) {
        mediaPaths.addAll(pickedFiles.map((e) => e.path));
        _validatePost();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick media');
    }
  }

  Future<void> _pickCamera() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
      if (photo != null) {
        mediaPaths.add(photo.path);
        _validatePost();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to open camera');
    }
  }

  void _showEmojiPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          height: 300,
          color: Colors.white,
          child: GridView.count(
            crossAxisCount: 7,
            padding: const EdgeInsets.all(10),
            children: ['😀', '😂', '😍', '🙏', '🔥', '👍', '❤️', '🎉', '😢', '😎', '🤔', '💯', '✨', '🙌']
                .map((emoji) => InkWell(
                      onTap: () {
                        _textController.text += emoji;
                        _textController.selection = TextSelection.fromPosition(TextPosition(offset: _textController.text.length));
                        _validatePost();
                        Navigator.pop(context);
                      },
                      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 28))),
                    ))
                .toList(),
          ),
        );
      },
    );
  }

  void _removeMedia(int index) {
    mediaPaths.removeAt(index);
    _validatePost();
  }

  void _submitPost() async {
    if (!isPostEnabled.value) return;

    // Instantly disable to prevent multiple clicks
    isPostEnabled.value = false;

    await _postController.addPost(
      content: _textController.text.trim(),
      mediaPaths: mediaPaths.toList(),
      visibility: selectedVisibility.value,
    );

    // Navigate to Feed Screen
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: const Text('New post', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          Obx(() => TextButton(
            onPressed: isPostEnabled.value ? _submitPost : null,
            child: Text(
              'Share',
              style: TextStyle(
                color: isPostEnabled.value ? const Color(0xFF0095F6) : const Color(0xFF0095F6).withOpacity(0.5),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          )),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 25,
                    backgroundImage: AssetImage('assets/profile.jpg'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Row(
                          children: [
                            const Text('Akash Mahapatra', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(width: 10),
                            VisibilityDropdown(selectedVisibility: selectedVisibility),
                          ],
                        ),
                        TextField(
                          controller: _textController,
                          maxLines: null,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: "What's on your mind?",
                            hintStyle: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          style: const TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              
              // Hashtag Suggestions
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildSuggestion('#flutter'),
                    _buildSuggestion('#coding'),
                    _buildSuggestion('#developer'),
                    _buildSuggestion('@john'),
                    _buildSuggestion('@alex'),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // Media Preview
              Obx(() => MediaPreviewWidget(
                mediaPaths: mediaPaths.toList(),
                onRemove: _removeMedia,
              )),
              
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade300)),
        ),
        child: SafeArea(
          child: Row(
            children: [
              IconButton(
                onPressed: _pickMedia,
                icon: const Icon(Icons.photo_library_outlined, color: Colors.black, size: 28),
              ),
              IconButton(
                onPressed: _pickCamera,
                icon: const Icon(Icons.camera_alt_outlined, color: Colors.black, size: 28),
              ),
              IconButton(
                onPressed: _showEmojiPicker,
                icon: const Icon(Icons.emoji_emotions_outlined, color: Colors.black, size: 28),
              ),
              const Spacer(),
              const Text('Drafts', style: TextStyle(color: Color(0xFF0095F6), fontWeight: FontWeight.bold)),
              const SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestion(String text) {
    return GestureDetector(
      onTap: () {
        _textController.text += ' $text ';
        _textController.selection = TextSelection.fromPosition(TextPosition(offset: _textController.text.length));
        _validatePost();
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF0095F6).withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          text,
          style: const TextStyle(color: Color(0xFF0095F6), fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
}
