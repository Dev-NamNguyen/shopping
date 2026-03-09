import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:vnb_ban_hang/core/mixins/lifecycle_aware.mixin.dart';

class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> with LifecycleAwareMixin {
  final List<String> videoIds = [
    'PIK4Tveyw3c',
    'e3QUSLG23fQ',
    'zj7XhHDz39Q',
    'tN8j34o2sAA',
  ];

  final Map<int, YoutubePlayerController> _controllers = {};
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _initializeController(0);
    _controllers[0]!.addListener(() {
      if (_controllers[0]!.value.isPlaying && !_controllers.containsKey(1)) {
        _initializeController(1);
      }
    });
  }

  void _initializeController(int index) {
    if (index >= videoIds.length || _controllers.containsKey(index)) return;

    final controller = YoutubePlayerController(
      initialVideoId: videoIds[index],
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        loop: true,
        controlsVisibleAtStart: true,
        hideControls: false,
        hideThumbnail: true,
        enableCaption: false,
        forceHD: true,
      ),
    );
    _controllers[index] = controller;
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  void onScreenResumed() {
    super.onScreenResumed();

    // Resume current video when screen becomes active
    if (_controllers.containsKey(_currentIndex)) {
      _controllers[_currentIndex]!.play();
    }
  }

  @override
  void onScreenPaused() {
    super.onScreenPaused();

    _controllers[_currentIndex]?.pause();
    // Pause all videos when screen becomes inactive
    // for (final controller in _controllers.values) {
    //   if (controller.value.isPlaying) {
    //     controller.pause();
    //   }
    // }
  }

  Widget _buildOverlayUI(int index) {
    return Positioned.fill(
      child: Stack(
        children: [
          // Caption + username
          Positioned(
            left: 16,
            bottom: 80,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '@user_$index',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '🔥 Đây là caption cho video #$index cực chất',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

          // Right side icons
          Positioned(
            right: 16,
            bottom: 80,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: NetworkImage(
                    'https://i.pravatar.cc/150?img=$index',
                  ),
                ),
                const SizedBox(height: 16),
                const Icon(
                  Icons.favorite_border,
                  color: Colors.white,
                  size: 32,
                ),
                const SizedBox(height: 16),
                const Icon(Icons.comment, color: Colors.white, size: 32),
                const SizedBox(height: 16),
                const Icon(Icons.share, color: Colors.white, size: 32),
              ],
            ),
          ),

          // Music disc
          const Positioned(
            bottom: 20,
            right: 16,
            child: CircleAvatar(
              backgroundColor: Colors.black,
              radius: 20,
              child: Icon(Icons.music_note, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: PageView.builder(
          scrollDirection: Axis.vertical,
          itemCount: videoIds.length,
          onPageChanged: (index) {
            // Pause video cũ
            final previousController = _controllers[_currentIndex];
            if (previousController != null &&
                previousController.value.isPlaying) {
              previousController.pause();
            }

            // Cập nhật index
            setState(() {
              _currentIndex = index;
            });

            // Preload video tiếp theo
            _initializeController(index + 1);
          },
          itemBuilder: (context, index) {
            final controller = _controllers[index];

            if (controller == null) {
              return Center(child: CircularProgressIndicator());
            }

            return Stack(
              fit: StackFit.expand,
              children: [
                YoutubePlayer(
                  controller: controller,
                  showVideoProgressIndicator: false,
                ),
                // _buildOverlayUI(index),
              ],
            );
          },
        ),
      ),
    );
  }
}
