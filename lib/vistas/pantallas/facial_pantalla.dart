import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/acceso_viewmodel.dart';

class FacialPantalla extends StatefulWidget {
  const FacialPantalla({super.key});

  @override
  State<FacialPantalla> createState() => _FacialPantallaState();
}

class _FacialPantallaState extends State<FacialPantalla> {
  CameraController? _cameraController;
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true,
      enableLandmarks: true,
      minFaceSize: 0.15,
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  bool _inicializando = true;
  bool _verificando = false;
  bool _camaraDisponible = true;
  bool _rostroOk = false;
  String? _errorLocal;

  @override
  void initState() {
    super.initState();
    _iniciarCamara();
  }

  Future<void> _iniciarCamara() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (!mounted) return;
        setState(() {
          _camaraDisponible = false;
          _inicializando = false;
          _errorLocal = 'No se encontró cámara disponible en el dispositivo.';
        });
        return;
      }

      final frontal = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        frontal,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _cameraController = controller;
        _inicializando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _camaraDisponible = false;
        _inicializando = false;
        _errorLocal = 'No se pudo acceder a la cámara frontal.';
      });
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  Future<void> _verificarRostro() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized || _verificando) {
      return;
    }

    final vm = context.read<AccesoViewModel>();
    setState(() {
      _verificando = true;
      _errorLocal = null;
    });

    XFile? foto;
    try {
      foto = await controller.takePicture();
      final inputImage = InputImage.fromFilePath(foto.path);
      final faces = await _faceDetector.processImage(inputImage);

      if (!mounted) return;

      if (faces.isEmpty) {
        _manejarFallo(vm, 'No se detectó ningún rostro.');
        return;
      }

      if (faces.length > 1) {
        _manejarFallo(vm, 'Debe aparecer solo un rostro.');
        return;
      }

      final face = faces.first;
      final ojoIzq = face.leftEyeOpenProbability;
      final ojoDer = face.rightEyeOpenProbability;
      if ((ojoIzq != null && ojoIzq < 0.35) ||
          (ojoDer != null && ojoDer < 0.35)) {
        _manejarFallo(vm, 'Mantén los ojos abiertos frente a la cámara.');
        return;
      }

      setState(() => _rostroOk = true);
      await vm.completarAcceso(conRostro: true);
      if (!mounted) return;

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Inicio de sesión exitoso. Bienvenido a la aplicación'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushNamedAndRemoveUntil(context, '/principal', (_) => false);
    } catch (_) {
      if (!mounted) return;
      _manejarFallo(vm, 'No se pudo verificar el rostro.');
    } finally {
      if (foto != null) {
        try {
          final archivo = File(foto.path);
          if (await archivo.exists()) {
            await archivo.delete();
          }
        } catch (_) {}
      }
      if (mounted) {
        setState(() => _verificando = false);
      }
    }
  }

  void _manejarFallo(AccesoViewModel vm, String motivo) {
    vm.registrarError(motivo);
    setState(() => _errorLocal = vm.mensajeError);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(vm.mensajeError ?? motivo),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.red.shade700,
      ),
    );

    if (vm.bloqueado) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorBorde = _rostroOk
        ? Colors.green
        : (_errorLocal != null ? Colors.red : const Color(0xFF1E3A8A));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reconocimiento facial'),
        centerTitle: true,
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Ubica tu rostro dentro del círculo',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: colorBorde, width: 4),
                    ),
                    child: ClipOval(
                      child: SizedBox(
                        width: 220,
                        height: 220,
                        child: _construirVisorCamara(),
                      ),
                    ),
                  ),
                  if (_errorLocal != null) ...[
                    const SizedBox(height: 18),
                    Text(
                      _errorLocal!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  if (_camaraDisponible)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed:
                            _inicializando || _verificando ? null : _verificarRostro,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3A8A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: _verificando
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.face_rounded),
                        label: Text(
                          _verificando ? 'Verificando...' : 'Verificar rostro',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () async {
                          final vm = context.read<AccesoViewModel>();
                          await vm.completarAcceso(conRostro: false);
                          if (!context.mounted) return;
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/principal',
                            (_) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3A8A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Continuar sin cámara'),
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

  Widget _construirVisorCamara() {
    if (_inicializando) {
      return const Center(child: CircularProgressIndicator());
    }

    final controller = _cameraController;
    if (!_camaraDisponible || controller == null || !controller.value.isInitialized) {
      return Container(
        color: Colors.grey.shade200,
        child: const Icon(
          Icons.videocam_off_rounded,
          size: 56,
          color: Colors.grey,
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: 220,
        child: CameraPreview(controller),
      ),
    );
  }
}
