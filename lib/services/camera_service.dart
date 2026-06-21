import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';

class CameraService {
  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  bool _isInitialized = false;

  List<CameraDescription> get cameras => _cameras;
  CameraController? get controller => _controller;
  bool get isInitialized => _isInitialized;

  Future<void> loadCameras() async {
    _cameras = await availableCameras();
  }

  Future<void> initializeCamera(CameraDescription camera) async {
    _controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
    );
    await _controller!.initialize();
    _isInitialized = true;
  }

  Future<String?> takePicture() async {
    if (_controller == null || !_isInitialized) return null;
    try {
      final XFile picture = await _controller!.takePicture();
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String imagePath = '${appDir.path}/captured_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(picture.path).copy(imagePath);
      return imagePath;
    } catch (e) {
      return null;
    }
  }

  void dispose() {
    _controller?.dispose();
    _controller = null;
    _isInitialized = false;
  }
}

class OCRService {
  final TextRecognizer _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  Future<String> preprocessAndExtract(String imagePath) async {
    final File file = File(imagePath);
    final Uint8List imageBytes = await file.readAsBytes();
    final img.Image? originalImage = img.decodeImage(imageBytes);
    if (originalImage == null) return '';

    final img.Image grayscaleImage = img.grayscale(originalImage);
    final img.Image enhancedImage = img.adjustColor(
      grayscaleImage,
      contrast: 1.5,
    );

    final Directory tempDir = await getTemporaryDirectory();
    final String enhancedPath = '${tempDir.path}/enhanced_${DateTime.now().millisecondsSinceEpoch}.jpg';
    File(enhancedPath).writeAsBytesSync(img.encodeJpg(enhancedImage));

    final inputImage = InputImage.fromFilePath(enhancedPath);
    final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
    await _textRecognizer.close();
    return recognizedText.text;
  }

  Future<String> saveToFile(String text) async {
    String directoryPath;
    final prefs = await SharedPreferences.getInstance();
    final customPath = prefs.getString('ocr_save_path');

    if (customPath != null && Directory(customPath).existsSync()) {
      directoryPath = customPath;
    } else {
      final Directory appDir = await getApplicationDocumentsDirectory();
      directoryPath = appDir.path;
    }

    final String filePath = '$directoryPath/ocr_${DateTime.now().millisecondsSinceEpoch}.txt';
    final File file = File(filePath);
    await file.writeAsString(text);
    return filePath;
  }
}