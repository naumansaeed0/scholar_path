// lib/flows/student/widgets/video_player_widget.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:video_player/video_player.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart'; // Use refactored indicator

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;

  const VideoPlayerWidget({super.key, required this.videoUrl});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  VideoPlayerController? _controller;
  bool _isPlaying = false;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeVideoPlayer();
  }

  Future<void> _initializeVideoPlayer() async {
    // Ensure URL is valid before attempting to initialize
    if (Uri.tryParse(widget.videoUrl)?.hasAbsolutePath ?? false) {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      try {
        await _controller!.initialize();
        _controller!.addListener(() { // Listen to playback state
          if (mounted && _isPlaying != _controller!.value.isPlaying) {
            setState(() {
              _isPlaying = _controller!.value.isPlaying;
            });
          }
        });
        if (mounted) setState(() => _isLoading = false);
      } catch (e) {
        if (mounted) {
          setState(() {
            _errorMessage = "Could not load video: ${e.toString()}";
            _isLoading = false;
          });
        }
        print("❌ VideoPlayer Error: $e");
      }
    } else {
      if (mounted) {
        setState(() {
          _errorMessage = "Invalid video URL provided.";
          _isLoading = false;
        });
      }
    }
  }


  @override
  void dispose() {
    // Ensure controller is disposed ONLY if it was initialized
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    if (_controller == null) return;
    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
        _isPlaying = false;
      } else {
        // If playback finished, restart
        if (_controller!.value.position == _controller!.value.duration) {
          _controller!.seekTo(Duration.zero);
        }
        _controller!.play();
        _isPlaying = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_isLoading) {
      return const AspectRatio(aspectRatio: 16 / 9, child: LoadingIndicator());
    }

    if (_errorMessage != null) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          color: colorScheme.errorContainer,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.mediumSpacing),
              child: Text(
                _errorMessage!,
                style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onErrorContainer),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      // Should not happen if error handling is correct, but safe fallback
      return const AspectRatio(aspectRatio: 16 / 9, child: Center(child: Text("Video player error")));
    }

    return AspectRatio(
      // Use video's aspect ratio after initialization
      aspectRatio: _controller!.value.aspectRatio,
      child: Stack(
        alignment: Alignment.center, // Center play button
        children: [
          // Video Player
          VideoPlayer(_controller!),

          // Play/Pause Button Overlay (shown when paused or initially)
          if (!_isPlaying || _controller!.value.position == Duration.zero)
            Container(
              color: Colors.black.withOpacity(0.3), // Dark overlay
              child: Center(
                child: IconButton(
                  iconSize: 64, // Larger play button
                  icon: Icon(
                    _isPlaying ? Icons.pause_circle_filled_outlined : Icons.play_circle_fill_outlined,
                    color: Colors.white.withOpacity(0.8),
                  ),
                  onPressed: _togglePlayPause,
                ),
              ),
            ),


          // Progress Indicator at the bottom
          Align(
            alignment: Alignment.bottomCenter,
            child: VideoProgressIndicator(
              _controller!,
              allowScrubbing: true,
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0), // Add padding
              colors: VideoProgressColors(
                playedColor: colorScheme.primary, // Use theme primary
                // Use background with opacity for buffered/background
                bufferedColor: colorScheme.onSurface.withOpacity(0.3),
                backgroundColor: colorScheme.onSurface.withOpacity(0.1),
              ),
            ),
          ),

          // Optional: Tap gesture to show/hide controls (more advanced)
          GestureDetector(
            onTap: _togglePlayPause, // Simple toggle on tap for now
          ),
        ],
      ),
    );
  }
}