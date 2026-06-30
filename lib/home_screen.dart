import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;
import 'package:veior_apps/colors.dart';
import 'package:veior_apps/config/size_config.dart';

enum ScanState { beforeScan, scanning, afterScan }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  static String routeName = '/home-screen';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Variabel State Management
  ScanState currentState = ScanState.beforeScan;

  // Variabel Kamera
  CameraController? _cameraController;
  List<CameraDescription>? cameras;

  // Variabel Hasil Scan
  bool isProcessing = false;
  String? resultMessage;
  Uint8List? resultImageBytes;

  Future<void> _startCamera() async {
    cameras = await availableCameras();
    if (cameras != null && cameras!.isNotEmpty) {
      // Panggil kamera belakang dengan resolusi medium (mendekati rasio 4:3)
      _cameraController = CameraController(
        cameras![0],
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      if (!mounted) return;

      setState(() {
        currentState = ScanState.scanning;
      });
    }
  }

  void _stopCamera() {
    _cameraController?.dispose();
    _cameraController = null;
  }

  // --- LOGIKA KIRIM FOTO KE API PYTHON ---
  Future<void> _takeAndScanPicture() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    setState(() {
      isProcessing = true; // Nyalakan loading
    });
    try {
      final XFile image = await _cameraController!.takePicture();
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('http://10.227.122.134:5000/scan'),
      );
      request.files.add(await http.MultipartFile.fromPath('image', image.path));

      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var jsonData = json.decode(responseData);

        setState(() {
          resultMessage = jsonData['message'];
          resultImageBytes = base64Decode(jsonData['image_base64']);
          currentState = ScanState.afterScan;
          isProcessing = false;

          // PINDAHKAN _stopCamera() KE SINI (Aman karena UI sudah pindah fase)
          _stopCamera();
        });
      } else {
        _showError(
          "Gagal terhubung ke Server AI. Status: ${response.statusCode}",
        );
      }
    } catch (e) {
      _showError(
        "Terjadi kesalahan: Server Python belum nyala atau IP berubah Bro!",
      );
    }
  }

  void _showError(String message) {
    setState(() {
      isProcessing = false;
      currentState = ScanState.beforeScan;
      // Matikan kamera juga di sini untuk buang memori jika terjadi error
      _stopCamera();
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _resetScan() {
    setState(() {
      resultMessage = null;
      resultImageBytes = null;
      currentState = ScanState.beforeScan;
    });
  }

  @override
  void dispose() {
    _stopCamera();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    const Color softGreenBox = backgroundBox;
    const Color textGreen = primary;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Image.asset('assets/images/logo/App Logo-BG.png', width: 40),
                  const SizedBox(width: 10),
                  const Text(
                    'VEOIR',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: textGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  Container(width: 4, height: 15, color: primary),
                  const SizedBox(width: 8),
                  const Text(
                    'Halo 👋, Selamat Datang di VEOIR',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (currentState == ScanState.beforeScan) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: softGreenBox,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Ketuk Tombol Untuk Memulai Scan',
                        style: TextStyle(
                          color: textGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: _startCamera,
                        icon: const Icon(
                          Icons.photo_camera_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                        label: const Text(
                          'Mulai Scan',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: blueSky,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: softGreenBox,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/logo/App Logo-BG.png',
                        width: 60,
                      ),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Veoir AI Siap Bekerja!',
                          style: TextStyle(
                            color: primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Silahkan ambil foto dan temukan\nberagam jenis Mobil di sekitar Anda!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: textGreen,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (currentState == ScanState.scanning) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: softGreenBox,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Harap pegang kamera dengan Stabil!',
                        style: TextStyle(
                          color: textGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: AspectRatio(
                          aspectRatio: 1 / 1,
                          child:
                              _cameraController != null &&
                                  _cameraController!.value.isInitialized
                              ? CameraPreview(_cameraController!)
                              : const Center(
                                  child: CircularProgressIndicator(),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      isProcessing
                          ? const CircularProgressIndicator(color: primary)
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Container(
                                  width: 20,
                                  height: 4,
                                  color: primary,
                                ), // Dekorasi min kiri
                                GestureDetector(
                                  onTap: _takeAndScanPicture,
                                  child: Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: primary,
                                        width: 4,
                                      ),
                                      color: softGreenBox,
                                    ),
                                    child: Center(
                                      child: Container(
                                        width: 40,
                                        height: 40,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 20,
                                  height: 4,
                                  color: primary,
                                ), // Dekorasi min kanan
                              ],
                            ),
                    ],
                  ),
                ),
              ],
              if (currentState == ScanState.afterScan &&
                  resultImageBytes != null) ...[
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: softGreenBox,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Preview Hasil Scan',
                        style: TextStyle(
                          color: textGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(
                          resultImageBytes!,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Box Keterangan
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: softGreenBox,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/logo/App Logo-BG.png',
                        width: 50,
                      ),
                      const SizedBox(height: 15),
                      Text(
                        resultMessage ?? 'Tidak ada hasil',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: textGreen,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _resetScan,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: blueSky,
                          minimumSize: const Size(double.infinity, 45),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Selesai!',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
