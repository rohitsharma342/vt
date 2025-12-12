import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../utils/constants.dart';

class VideoRecorder extends StatefulWidget {
  final String orderId;
  final String? existingVideoPath;
  final Function(String) onVideoUploaded;
  
  VideoRecorder({
    required this.orderId,
    this.existingVideoPath,
    required this.onVideoUploaded,
  });
  
  @override
  _VideoRecorderState createState() => _VideoRecorderState();
}

class _VideoRecorderState extends State<VideoRecorder> {
  VideoPlayerController? _videoController;
  bool _isPlaying = false;
  bool _isRecording = false;
  String? _currentVideoPath;
  
  @override
  void initState() {
    super.initState();
    _currentVideoPath = widget.existingVideoPath;
    if (_currentVideoPath != null) {
      _initializeVideoPlayer();
    }
  }
  
  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }
  
  void _initializeVideoPlayer() {
    if (_currentVideoPath != null) {
      if (kIsWeb) {
        _videoController = VideoPlayerController.network(_currentVideoPath!);
      } else {
        _videoController = VideoPlayerController.asset('assets/sample_video.mp4');
      }
      
      _videoController!.initialize().then((_) {
        setState(() {});
      }).catchError((error) {
        print('Error initializing video player: $error');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_currentVideoPath != null && _videoController != null) ..[
          _buildVideoPlayer(),
          SizedBox(height: 16),
        ],
        _buildRecordingControls(),
      ],
    );
  }
  
  Widget _buildVideoPlayer() {
    if (_videoController == null || !_videoController!.value.isInitialized) {
      return Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        ),
      );
    }
    
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.black,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: _videoController!.value.aspectRatio,
                child: VideoPlayer(_videoController!),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: VideoProgressIndicator(
                _videoController!,
                allowScrubbing: true,
                colors: VideoProgressColors(
                  playedColor: AppColors.primary,
                  backgroundColor: Colors.grey.shade400,
                ),
              ),
            ),
            Center(
              child: IconButton(
                iconSize: 50,
                icon: Icon(
                  _isPlaying ? Icons.pause_circle : Icons.play_circle,
                  color: Colors.white.withOpacity(0.8),
                ),
                onPressed: _togglePlayback,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildRecordingControls() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isRecording ? null : _startRecording,
            icon: Icon(
              _isRecording ? Icons.fiber_manual_record : Icons.videocam,
              color: _isRecording ? Colors.red : Colors.white,
            ),
            label: Text(
              _isRecording ? 'Recording...' : 'Record Video',
              style: TextStyle(
                color: _isRecording ? Colors.red : Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _isRecording ? Colors.grey.shade300 : AppColors.primary,
            ),
          ),
        ),
        if (_currentVideoPath != null) ..[
          SizedBox(width: 12),
          IconButton(
            onPressed: _deleteVideo,
            icon: Icon(Icons.delete, color: AppColors.danger),
            tooltip: 'Delete Video',
          ),
        ],
      ],
    );
  }
  
  void _togglePlayback() {
    if (_videoController != null && _videoController!.value.isInitialized) {
      setState(() {
        if (_isPlaying) {
          _videoController!.pause();
          _isPlaying = false;
        } else {
          _videoController!.play();
          _isPlaying = true;
        }
      });
    }
  }
  
  void _startRecording() async {
    if (kIsWeb) {
      _showWebRecordingDialog();
      return;
    }
    
    setState(() {
      _isRecording = true;
    });
    
    await Future.delayed(Duration(seconds: 3));
    
    setState(() {
      _isRecording = false;
      _currentVideoPath = 'mock_video_path_${DateTime.now().millisecondsSinceEpoch}.mp4';
    });
    
    widget.onVideoUploaded(_currentVideoPath!);
    _initializeVideoPlayer();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Video recorded successfully!'),
        backgroundColor: AppColors.success,
      ),
    );
  }
  
  void _showWebRecordingDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Record Video'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.videocam,
                size: 64,
                color: AppColors.primary,
              ),
              SizedBox(height: 16),
              Text(
                'Video recording is simulated in web mode. In a real app, this would open the camera interface.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _currentVideoPath = 'simulated_video_${DateTime.now().millisecondsSinceEpoch}.mp4';
                });
                widget.onVideoUploaded(_currentVideoPath!);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Video recorded (simulated)!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: Text('Simulate Recording'),
            ),
          ],
        );
      },
    );
  }
  
  void _deleteVideo() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete Video'),
          content: Text('Are you sure you want to delete this video?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _videoController?.dispose();
                  _videoController = null;
                  _currentVideoPath = null;
                  _isPlaying = false;
                });
                widget.onVideoUploaded('');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Video deleted successfully!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
              ),
              child: Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}