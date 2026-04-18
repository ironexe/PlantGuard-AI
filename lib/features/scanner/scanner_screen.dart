import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../providers/diagnosis_provider.dart';
import '../results/results_bottom_sheet.dart';

enum ScanSource { camera, gallery }

class ScannerScreen extends StatefulWidget {
  final ScanSource source;
  const ScannerScreen({super.key, required this.source});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // Trigger image picking right after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) => _pickImage());
  }

  Future<void> _pickImage() async {
    // --- Permission Check ---
    if (widget.source == ScanSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        _showPermissionError();
        return;
      }
    }

    try {
      final XFile? xFile = await _picker.pickImage(
        source: widget.source == ScanSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (xFile == null) {
        // User cancelled — go back
        if (mounted) Navigator.pop(context);
        return;
      }

      final imageFile = File(xFile.path);
      if (!mounted) return;

      // Run diagnosis
      final provider = context.read<DiagnosisProvider>();
      await provider.diagnose(imageFile);

      if (!mounted) return;

      // Show results or error
      if (provider.state == DiagnosisState.success) {
        _showResultsSheet();
      } else if (provider.state == DiagnosisState.error) {
        _showErrorDialog(provider.errorMessage);
      }
    } catch (e) {
      _showErrorDialog('Failed to load image: $e');
    }
  }

  void _showPermissionError() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: const [
          Icon(Icons.no_photography_rounded, color: AppTheme.errorRed),
          SizedBox(width: 10),
          Text('Camera Permission Denied'),
        ]),
        content: const Text(
          'PlantGuard AI needs camera access to scan plants.\n\nPlease enable it in your device settings.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              openAppSettings();
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: const [
          Icon(Icons.error_outline_rounded, color: AppTheme.errorRed),
          SizedBox(width: 10),
          Text('Diagnosis Failed'),
        ]),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              context.read<DiagnosisProvider>().reset();
            },
            child: const Text('OK'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _pickImage(); // Retry
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showResultsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ResultsBottomSheet(),
    ).then((_) {
      // Return to home after closing sheet
      if (mounted) Navigator.pop(context);
      context.read<DiagnosisProvider>().reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: Consumer<DiagnosisProvider>(
        builder: (context, provider, _) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (provider.selectedImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.file(
                      provider.selectedImage!,
                      width: 260,
                      height: 260,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(height: 32),
                if (provider.state == DiagnosisState.loading) ...[
                  const CircularProgressIndicator(
                      color: AppTheme.lightGreen, strokeWidth: 3),
                  const SizedBox(height: 20),
                  Text(
                    'Analyzing plant health...',
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: Colors.white70),
                  ),
                ] else ...[
                  const CircularProgressIndicator(
                      color: AppTheme.lightGreen, strokeWidth: 3),
                  const SizedBox(height: 20),
                  Text(
                    'Preparing scan...',
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: Colors.white70),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}