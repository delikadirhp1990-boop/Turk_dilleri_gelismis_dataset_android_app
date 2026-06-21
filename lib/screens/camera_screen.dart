import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:camera/camera.dart';
import '../services/camera_service.dart';

class CameraScreen extends StatefulWidget {
  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  final CameraService _cameraService = CameraService();
  final OCRService _ocrService = OCRService();
  String? _imagePath;
  String _extractedText = '';
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraService.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraService.controller == null || !_cameraService.controller!.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _cameraService.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kamera izni gerekli')));
      Navigator.pop(context);
      return;
    }
    await _cameraService.loadCameras();
    if (_cameraService.cameras.isEmpty) return;
    await _cameraService.initializeCamera(_cameraService.cameras.first);
    setState(() {});
  }

  Future<void> _captureImage() async {
    final path = await _cameraService.takePicture();
    if (path != null) {
      setState(() {
        _imagePath = path;
        _isProcessing = true;
      });
      final text = await _ocrService.preprocessAndExtract(path);
      final savedFile = await _ocrService.saveToFile(text);
      setState(() {
        _extractedText = text;
        _isProcessing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Metin kaydedildi: $savedFile')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kamera & OCR'),
      ),
      body: _cameraService.isInitialized
          ? Stack(
        children: [
          CameraPreview(_cameraService.controller!),
          if (_imagePath != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                color: Colors.black87,
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.file(File(_imagePath!), height: 120),
                    const SizedBox(height: 8),
                    const Text('Çıkarılan Metin:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      _extractedText.isNotEmpty ? _extractedText : 'Metin bulunamadı.',
                      style: const TextStyle(color: Colors.white70),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
        ],
      )
          : const Center(child: CircularProgressIndicator()),
      floatingActionButton: _cameraService.isInitialized
          ? FloatingActionButton(
        onPressed: _isProcessing ? null : _captureImage,
        child: _isProcessing
            ? const CircularProgressIndicator(color: Colors.white)
            : const Icon(Icons.camera),
      )
          : null,
    );
  }
}