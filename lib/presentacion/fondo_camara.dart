import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

/// Cámara trasera con degradado de respaldo para emuladores y equipos sin cámara.
class FondoCamara extends StatefulWidget {
  const FondoCamara({super.key});

  @override
  State<FondoCamara> createState() => _FondoCamaraState();
}

class _FondoCamaraState extends State<FondoCamara> {
  CameraController? _controlador;
  bool _fallo = false;

  @override
  void initState() {
    super.initState();
    unawaited(_iniciar());
  }

  Future<void> _iniciar() async {
    try {
      final camaras = await availableCameras();
      if (camaras.isEmpty) throw StateError('No hay cámaras disponibles');
      final trasera = camaras.firstWhere(
        (camara) => camara.lensDirection == CameraLensDirection.back,
        orElse: () => camaras.first,
      );
      final controlador = CameraController(
        trasera,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controlador.initialize();
      if (!mounted) {
        await controlador.dispose();
        return;
      }
      setState(() => _controlador = controlador);
    } catch (_) {
      if (mounted) setState(() => _fallo = true);
    }
  }

  @override
  void dispose() {
    final controlador = _controlador;
    if (controlador != null) unawaited(controlador.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controlador = _controlador;
    if (controlador != null && controlador.value.isInitialized) {
      final tamano = controlador.value.previewSize;
      if (tamano != null) {
        return SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: tamano.height,
              height: tamano.width,
              child: CameraPreview(controlador),
            ),
          ),
        );
      }
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1B2A49), Color(0xFF4A6FA5), Color(0xFFD9A066)],
        ),
      ),
      child: _fallo
          ? const Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Sin cámara: usando fondo simulado',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            )
          : null,
    );
  }
}
