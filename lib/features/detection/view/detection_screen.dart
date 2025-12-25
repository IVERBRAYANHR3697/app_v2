import 'dart:io';
import 'package:ciber_parte_full/config/theme/colors.dart';
import 'package:ciber_parte_full/features/detection/view_model/detection_repository_provider.dart';
import 'package:ciber_parte_full/features/detection/view_model/detection_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class DetectionScreen extends ConsumerStatefulWidget {
  const DetectionScreen({super.key});

  @override
  ConsumerState<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends ConsumerState<DetectionScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _image;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);
      if (pickedFile == null) return;

      final imageFile = File(pickedFile.path);
      setState(() => _image = imageFile);

      await ref
          .read(detectionViewModelProvider.notifier)
          .procesarImagen(imageFile);
    } catch (e) {
      _showSnackbar('❌ Error al seleccionar imagen: $e', isError: true);
    }
  }

  void _showSnackbar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontSize: 16)),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.blueAccent,
                      child: Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Tomar foto',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.green,
                      child: Icon(
                        Icons.photo_library,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Galería',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(detectionViewModelProvider);

    ref.listen<DetectionState>(detectionViewModelProvider, (previous, next) {
      if (_image != next.image) {
        setState(() {
          _image = next.image;
        });
      }

      if (next.message != null && next.message != previous?.message) {
        final isError =
            next.status == DetectionStatus.error ||
            (next.result != null && !next.result!.isValid);
        _showSnackbar(next.message!, isError: isError);
      }
    });

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Detección', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: AppColors.azulAviacionOscuro,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onTap: _showImageSourceDialog,
                borderRadius: BorderRadius.circular(100),
                child: Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    color: Colors.blueAccent.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.blueAccent, width: 2),
                  ),
                  child: const Icon(
                    Icons.add_a_photo,
                    size: 50,
                    color: Colors.blueAccent,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              if (_image != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(_image!, height: 300, fit: BoxFit.cover),
                ),

              const SizedBox(height: 20),

              if (state.status == DetectionStatus.loading)
                _buildStepper(state.currentStep),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepper(DetectionStep currentStep) {
    final steps = [
      {'title': 'Escaneando firma y sello'},
      {'title': 'Analizando firma y sello'},
      {'title': 'Subiendo imagen al servidor'},
    ];

    final currentIndex = DetectionStep.values.indexOf(currentStep);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(steps.length, (index) {
        final isActive = index == currentIndex;
        final isCompleted = index < currentIndex;

        IconData icon;
        Color iconColor;

        if (isCompleted) {
          icon = Icons.check_circle;
          iconColor = Colors.green;
        } else if (isActive) {
          icon = Icons.radio_button_checked;
          iconColor = Colors.orange;
        } else {
          icon = Icons.radio_button_unchecked;
          iconColor = Colors.grey;
        }

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: iconColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  steps[index]['title']!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    color: isCompleted || isActive ? Colors.black : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
