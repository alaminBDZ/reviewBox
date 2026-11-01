import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class GoogleCameraScreen extends StatefulWidget {
  const GoogleCameraScreen({super.key});

  @override
  State<GoogleCameraScreen> createState() => _GoogleCameraScreenState();
}

class _GoogleCameraScreenState extends State<GoogleCameraScreen>
    with TickerProviderStateMixin {
  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  int _selectedCameraIndex = 0;
  bool _isInitializing = true;
  bool _isCapturing = false;
  FlashMode _flashMode = FlashMode.auto;
  bool _showGrid = true;
  double _currentZoom = 1.0;
  double _minZoom = 1.0;
  double _maxZoom = 4.0;
  String _selectedMode = 'PHOTO';
  XFile? _lastCapturedFile;

  Offset? _focusPoint;
  late AnimationController _focusAnimController;

  static const _modes = ['NIGHT', 'PORTRAIT', 'PHOTO', 'VIDEO'];

  @override
  void initState() {
    super.initState();
    _focusAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) {
        await _setupController(_cameras[_selectedCameraIndex]);
      } else {
        if (mounted) setState(() => _isInitializing = false);
      }
    } catch (e) {
      debugPrint('Camera init error: $e');
      if (mounted) setState(() => _isInitializing = false);
    }
  }

  Future<void> _setupController(CameraDescription camera) async {
    if (_controller != null) {
      await _controller!.dispose();
    }

    _controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await _controller!.initialize();
      _minZoom = await _controller!.getMinZoomLevel();
      _maxZoom = await _controller!.getMaxZoomLevel();
      await _controller!.setFlashMode(_flashMode);
      if (mounted) setState(() => _isInitializing = false);
    } catch (e) {
      debugPrint('Controller error: $e');
      if (mounted) setState(() => _isInitializing = false);
    }
  }

  Future<void> _toggleCamera() async {
    if (_cameras.length < 2) return;
    setState(() => _isInitializing = true);
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await _setupController(_cameras[_selectedCameraIndex]);
  }

  Future<void> _toggleFlash() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    FlashMode nextMode;
    switch (_flashMode) {
      case FlashMode.auto:
        nextMode = FlashMode.always;
        break;
      case FlashMode.always:
        nextMode = FlashMode.torch;
        break;
      case FlashMode.torch:
        nextMode = FlashMode.off;
        break;
      case FlashMode.off:
        nextMode = FlashMode.auto;
        break;
    }
    await _controller!.setFlashMode(nextMode);
    setState(() => _flashMode = nextMode);
  }

  Future<void> _onTapToFocus(TapDownDetails details, BoxConstraints constraints) async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    final Offset offset = Offset(
      details.localPosition.dx / constraints.maxWidth,
      details.localPosition.dy / constraints.maxHeight,
    );

    try {
      await _controller!.setFocusPoint(offset);
      await _controller!.setExposurePoint(offset);
      setState(() {
        _focusPoint = details.localPosition;
      });
      _focusAnimController.forward(from: 0.0);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _focusPoint = null);
      });
    } catch (e) {
      debugPrint('Focus error: $e');
    }
  }

  Future<void> _takePhoto() async {
    if (_controller == null || !_controller!.value.isInitialized || _isCapturing) return;

    setState(() => _isCapturing = true);
    try {
      final XFile photo = await _controller!.takePicture();
      if (!mounted) return;
      setState(() {
        _lastCapturedFile = photo;
        _isCapturing = false;
      });

      // Confirm and return path
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Photo captured with Google Camera API!'),
          action: SnackBarAction(
            label: 'USE PHOTO',
            textColor: AppColors.primary,
            onPressed: () => Navigator.pop(context, photo.path),
          ),
        ),
      );
    } catch (e) {
      debugPrint('Capture error: $e');
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  @override
  void dispose() {
    _focusAnimController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopToolbar(),
            Expanded(child: _buildCameraPreview()),
            _buildModeSelector(),
            _buildShutterControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopToolbar() {
    IconData flashIcon;
    switch (_flashMode) {
      case FlashMode.always:
        flashIcon = Icons.flash_on_rounded;
        break;
      case FlashMode.torch:
        flashIcon = Icons.highlight_rounded;
        break;
      case FlashMode.off:
        flashIcon = Icons.flash_off_rounded;
        break;
      case FlashMode.auto:
        flashIcon = Icons.flash_auto_rounded;
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
            onPressed: () => Navigator.pop(context, _lastCapturedFile?.path),
          ),
          IconButton(
            icon: Icon(flashIcon, color: Colors.white, size: 24),
            onPressed: _toggleFlash,
          ),
          IconButton(
            icon: Icon(
              _showGrid ? Icons.grid_on_rounded : Icons.grid_off_rounded,
              color: _showGrid ? AppColors.primary : Colors.white70,
              size: 24,
            ),
            onPressed: () => setState(() => _showGrid = !_showGrid),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white, size: 24),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Google Camera Mode: High Quality HDR+ Enabled')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (_isInitializing || _controller == null || !_controller!.value.isInitialized) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 14),
            Text(
              'Initializing Google Camera API...',
              style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTapDown: (details) => _onTapToFocus(details, constraints),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: CameraPreview(_controller!),
              ),
              if (_showGrid) CustomPaint(painter: _GridOverlayPainter()),
              if (_focusPoint != null)
                Positioned(
                  left: _focusPoint!.dx - 30,
                  top: _focusPoint!.dy - 30,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.star, width: 2),
                    ),
                  ),
                ),
              // Zoom Controls
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [1.0, 2.0, 3.0].map((z) {
                        final selected = (_currentZoom - z).abs() < 0.2;
                        return GestureDetector(
                          onTap: () async {
                            final targetZoom = z.clamp(_minZoom, _maxZoom);
                            await _controller?.setZoomLevel(targetZoom);
                            setState(() => _currentZoom = targetZoom);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '${z.toInt()}x',
                              style: TextStyle(
                                color: selected ? AppColors.star : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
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

  Widget _buildModeSelector() {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _modes.length,
        itemBuilder: (context, i) {
          final mode = _modes[i];
          final selected = mode == _selectedMode;
          return GestureDetector(
            onTap: () => setState(() => _selectedMode = mode),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(
                mode,
                style: TextStyle(
                  color: selected ? AppColors.star : Colors.white60,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildShutterControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(30, 10, 30, 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Captured Thumbnail Preview
          GestureDetector(
            onTap: () {
              if (_lastCapturedFile != null) {
                Navigator.pop(context, _lastCapturedFile!.path);
              }
            },
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white12,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white30, width: 2),
                image: _lastCapturedFile != null
                    ? DecorationImage(
                        image: FileImage(File(_lastCapturedFile!.path)),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: _lastCapturedFile == null
                  ? const Icon(Icons.photo_library_outlined, color: Colors.white, size: 24)
                  : null,
            ),
          ),

          // Google Camera Shutter Button
          GestureDetector(
            onTap: _takePhoto,
            child: Container(
              width: 80,
              height: 80,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: _isCapturing ? AppColors.error : Colors.white,
                  shape: BoxShape.circle,
                ),
                child: _isCapturing
                    ? const Center(
                        child: SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                        ),
                      )
                    : null,
              ),
            ),
          ),

          // Flip Camera
          GestureDetector(
            onTap: _toggleCamera,
            child: Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: Colors.white12,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.flip_camera_ios_rounded, color: Colors.white, size: 26),
            ),
          ),
        ],
      ),
    );
  }
}

class _GridOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..strokeWidth = 1.0;

    final double w = size.width;
    final double h = size.height;

    canvas.drawLine(Offset(w / 3, 0), Offset(w / 3, h), paint);
    canvas.drawLine(Offset(2 * w / 3, 0), Offset(2 * w / 3, h), paint);
    canvas.drawLine(Offset(0, h / 3), Offset(w, h / 3), paint);
    canvas.drawLine(Offset(0, 2 * h / 3), Offset(w, 2 * h / 3), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
