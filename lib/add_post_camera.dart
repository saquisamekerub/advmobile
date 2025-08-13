import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'post_data.dart';
import 'home.dart';

class AddPostCameraScreen extends StatefulWidget {
  const AddPostCameraScreen({super.key});

  @override
  State<AddPostCameraScreen> createState() => _AddPostCameraScreenState();
}

class _AddPostCameraScreenState extends State<AddPostCameraScreen> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  int _selectedCameraIdx = 0;
  bool _isCameraInitialized = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    _cameras = await availableCameras();
    if (_cameras != null && _cameras!.isNotEmpty) {
      _controller = CameraController(
        _cameras![_selectedCameraIdx],
        ResolutionPreset.medium,
      );
      await _controller!.initialize();
      setState(() {
        _isCameraInitialized = true;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _switchCamera() async {
    if (_cameras == null || _cameras!.length < 2) return;
    _selectedCameraIdx = (_selectedCameraIdx + 1) % _cameras!.length;
    _controller = CameraController(
      _cameras![_selectedCameraIdx],
      ResolutionPreset.medium,
    );
    await _controller!.initialize();
    setState(() {});
  }

  Future<void> _capturePhoto() async {
    if (!_controller!.value.isInitialized || _controller!.value.isTakingPicture)
      return;
    try {
      final XFile file = await _controller!.takePicture();
      if (!mounted) return;
      if (kIsWeb) {
        final bytes = await file.readAsBytes();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddPostFormScreen(imageBytes: bytes),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddPostFormScreen(imagePath: file.path),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: _isCameraInitialized && _controller != null
                ? CameraPreview(_controller!)
                : const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                    ),
                  ),
          ),
          // Top bar (flash, close)
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.flash_off, color: Colors.white),
                  onPressed: () {
                    // Flash toggle can be implemented here
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
          // Bottom bar (gallery, capture, switch camera)
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: const Icon(Icons.photo_library,
                      color: Colors.white, size: 32),
                  onPressed: () {
                    // Open gallery
                  },
                ),
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  child: IconButton(
                    icon:
                        const Icon(Icons.circle, color: Colors.white, size: 48),
                    onPressed: _isCameraInitialized ? _capturePhoto : null,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.cameraswitch,
                      color: Colors.white, size: 32),
                  onPressed: _isCameraInitialized ? _switchCamera : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Add this import at the top with others
// import 'add_post_form.dart';

// Add this class at the end of the file
class AddPostFormScreen extends StatefulWidget {
  final String? imagePath;
  final Uint8List? imageBytes;
  const AddPostFormScreen({super.key, this.imagePath, this.imageBytes});

  @override
  State<AddPostFormScreen> createState() => _AddPostFormScreenState();
}

class _AddPostFormScreenState extends State<AddPostFormScreen> {
  final TextEditingController _captionController = TextEditingController();
  String _audience = "Everyone";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F3E7),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.black12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: kIsWeb
                            ? (widget.imageBytes != null
                                ? Image.memory(
                                    widget.imageBytes!,
                                    width: double.infinity,
                                    height: 160,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: double.infinity,
                                    height: 160,
                                    color: Colors.grey[300],
                                    child: const Center(
                                      child: Text(
                                        "No image available",
                                        style: TextStyle(color: Colors.black54),
                                      ),
                                    ),
                                  ))
                            : (widget.imagePath != null
                                ? Image.file(
                                    File(widget.imagePath!),
                                    width: double.infinity,
                                    height: 160,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: double.infinity,
                                    height: 160,
                                    color: Colors.grey[300],
                                    child: const Center(
                                      child: Text(
                                        "No image available",
                                        style: TextStyle(color: Colors.black54),
                                      ),
                                    ),
                                  )),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white70,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, size: 20),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _captionController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Add a caption......",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.black12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.remove_red_eye_outlined, size: 20),
                        const SizedBox(width: 8),
                        const Text("Audience",
                            style: TextStyle(fontWeight: FontWeight.w500)),
                        const Spacer(),
                        Text(_audience,
                            style: const TextStyle(color: Colors.grey)),
                        const Icon(Icons.arrow_forward_ios,
                            size: 16, color: Colors.grey),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFDF6C3),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        // Add post to global list and go back to feed
                        posts.insert(0, {
                          'username': 'leahkateb',
                          'imagePath': widget.imagePath,
                          'imageBytes': widget.imageBytes, // Add this line
                          'caption': _captionController.text,
                          'likesText': 'Liked by miguel_harichi and others',
                          'commentsText': 'View all 0 comments',
                        });
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                              builder: (context) => const HomeScreen()),
                          (route) => false,
                        );
                      },
                      child: const Text("Post",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
