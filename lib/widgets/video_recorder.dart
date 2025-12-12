import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:camera/camera.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/constants.dart';
import '../services/supabase_service.dart';

class VideoRecorder extends StatefulWidget {
  final String orderId;
  final String? existingVideoPath;
  final Function(String) onVideoUploaded;
  
  const VideoRecorder({
    Key? key,
    required this.orderId,
    this.existingVideoPath,
    required this.onVideoUploaded,
  }) : super(key: key);

  @override
  _VideoRecorderState createState() => _VideoRecorderState();
}

class _VideoRecorderState extends State<VideoRecorder> {
  CameraController? _cameraController;
  VideoPlayerController? _videoPlayerController;
  final SupabaseService _supabaseService = Get.find<SupabaseService>();
  
  bool _isRecording = false;
  bool _isUploading = false;
  bool _hasPermission = false;
  String? _videoPath;
  String? _uploadedVideoUrl;
  
  @override
  void initState() {
    super.initState();
    _uploadedVideoUrl = widget.existingVideoPath;
    _checkPermissions();
  }
  
  @override
  void dispose() {
    _cameraController?.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }
  
  Future<void> _checkPermissions() async {
    final cameraStatus = await Permission.camera.request();
    final microphoneStatus = await Permission.microphone.request();
    
    setState(() {
      _hasPermission = cameraStatus.isGranted && microphoneStatus.isGranted;
    });
    
    if (_hasPermission) {
      await _initializeCamera();
    }
  }
  
  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _cameraController = CameraController(
          cameras.first,
          ResolutionPreset.medium,
          enableAudio: true,
        );
        
        await _cameraController!.initialize();
        if (mounted) {
          setState(() {});
        }
      }
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }
  
  Future<void> _startRecording() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    
    try {
      await _cameraController!.startVideoRecording();
      setState(() {
        _isRecording = true;
      });
    } catch (e) {
      print('Error starting recording: $e');
    }
  }
  
  Future<void> _stopRecording() async {
    if (_cameraController == null || !_cameraController!.value.isRecordingVideo) {
      return;
    }
    
    try {
      final videoFile = await _cameraController!.stopVideoRecording();
      setState(() {
        _isRecording = false;
        _videoPath = videoFile.path;
      });
      
      await _initializeVideoPlayer();
    } catch (e) {
      print('Error stopping recording: $e');
    }
  }
  
  Future<void> _initializeVideoPlayer() async {
    if (_videoPath != null) {
      _videoPlayerController = VideoPlayerController.file(File(_videoPath!));
      await _videoPlayerController!.initialize();
      setState(() {});
    }
  }
  
  Future<void> _uploadVideo() async {
    if (_videoPath == null) return;
    
    setState(() {
      _isUploading = true;
    });
    
    try {
      final file = File(_videoPath!);
      final fileName = 'order_${widget.orderId}_${DateTime.now().millisecondsSinceEpoch}.mp4';
      
      final uploadedUrl = await _supabaseService.uploadFile(
        'order-videos',
        fileName,
        file,
      );
      
      setState(() {
        _uploadedVideoUrl = uploadedUrl;
        _videoPath = null;
      });
      
      widget.onVideoUploaded(uploadedUrl);
      
      Get.snackbar(
        'Success',
        'Video uploaded successfully',
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );
      
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to upload video: $e',
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }
  
  Future<void> _deleteVideo() async {
    if (_uploadedVideoUrl == null) return;
    
    try {
      // Extract file path from URL for deletion
      final uri = Uri.parse(_uploadedVideoUrl!);
      final pathSegments = uri.pathSegments;
      final fileName = pathSegments.last;
      
      await _supabaseService.deleteFile('order-videos', fileName);
      
      setState(() {
        _uploadedVideoUrl = null;
      });
      
      widget.onVideoUploaded('');
      
      Get.snackbar(
        'Success',
        'Video deleted successfully',
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );
      
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete video: $e',
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasPermission) {
      return _buildPermissionDenied();
    }
    
    if (_uploadedVideoUrl != null) {
      return _buildExistingVideo();
    }
    
    if (_videoPath != null) {
      return _buildVideoPreview();
    }
    
    return _buildCameraView();
  }
  
  Widget _buildPermissionDenied() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Icon(
            Icons.camera_alt_outlined,
            size: 48,
            color: AppColors.secondary,
          ),
          SizedBox(height: 8),
          Text(
            'Camera permission required',
            style: TextStyle(
              color: AppColors.secondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          ElevatedButton(
            onPressed: _checkPermissions,
            child: Text('Grant Permission'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCameraView() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return Container(
        height: 200,
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }
    
    return Column(
      children: [
        Container(
          height: 200,
          child: CameraPreview(_cameraController!),
        ),
        SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FloatingActionButton(
              onPressed: _isRecording ? _stopRecording : _startRecording,
              backgroundColor: _isRecording ? AppColors.danger : AppColors.primary,
              child: Icon(
                _isRecording ? Icons.stop : Icons.videocam,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildVideoPreview() {
    return Column(
      children: [
        if (_videoPlayerController != null && _videoPlayerController!.value.isInitialized)
          Container(
            height: 200,
            child: VideoPlayer(_videoPlayerController!),
          )
        else
          Container(
            height: 200,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          ),
        SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _videoPath = null;
                  _videoPlayerController?.dispose();
                  _videoPlayerController = null;
                });
              },
              icon: Icon(Icons.delete),
              label: Text('Retake'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
              ),
            ),
            ElevatedButton.icon(
              onPressed: _isUploading ? null : _uploadVideo,
              icon: _isUploading
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Icon(Icons.cloud_upload),
              label: Text(_isUploading ? 'Uploading...' : 'Upload'),
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildExistingVideo() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.success),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.videocam, color: AppColors.success),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Video uploaded successfully',
                  style: TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _uploadedVideoUrl = null;
                  });
                },
                icon: Icon(Icons.add),
                label: Text('Record New'),
              ),
              TextButton.icon(
                onPressed: _deleteVideo,
                icon: Icon(Icons.delete),
                label: Text('Delete'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.danger,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}