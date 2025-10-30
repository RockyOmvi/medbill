import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medbill/features/scanner/services/ocr_service.dart';
import 'package:medbill/shared/domain/models/bill.dart';
import 'package:medbill/core/theme/app_theme.dart';
class ScanBillScreen extends StatefulWidget {
  const ScanBillScreen({super.key});

  @override
  State<ScanBillScreen> createState() => _ScanBillScreenState();
}

class _ScanBillScreenState extends State<ScanBillScreen> {
  final ImagePicker _picker = ImagePicker();
  final OCRService _ocrService = OCRService();

  File? _imageFile;
  bool _isProcessing = false;
  bool _isImageSelected = false;
  String _processingStatus = '';
  Bill? _extractedBill;
  bool _showAdvancedOptions = false;
  double _imageQuality = 80;
  bool _enhanceImage = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args['source'] == 'gallery') {
        _getImageFromGallery();
      } else {
        _getImageFromCamera();
      }
    });
  }

  Future<void> _getImageFromCamera() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.rear,
      imageQuality: _imageQuality.toInt(),
    );

    if (photo != null) {
      setState(() {
        _imageFile = File(photo.path);
        _isImageSelected = true;
        _extractedBill = null;
      });
      _processBillImage();
    }
  }

  Future<void> _getImageFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: _imageQuality.toInt(),
    );

    if (image != null) {
      setState(() {
        _imageFile = File(image.path);
        _isImageSelected = true;
        _extractedBill = null;
      });
      _processBillImage();
    }
  }

  Future<void> _processBillImage() async {
    if (_imageFile == null) return;

    setState(() {
      _isProcessing = true;
      _processingStatus = 'Extracting text from image...';
    });

    try {
      if (_enhanceImage) {
        setState(() {
          _processingStatus = 'Enhancing image quality...';
        });
        // Optionally: Add image enhancement code here
      }

      // Step 1: OCR extraction
      final extractedText = await _ocrService.extractTextFromImage(_imageFile!);

      setState(() {
        _processingStatus = 'Analyzing bill content with AI...';
      });

      // Step 2: AI-based bill parsing
      final bill = await _ocrService.processBillText(extractedText);

      setState(() {
        _extractedBill = bill;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _processingStatus = 'Error: ${e.toString()}';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error processing bill: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildExtractedBillDetails() {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Extracted Bill Details',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/edit-bill',
                      arguments: {'bill': _extractedBill},
                    );
                  },
                ),
              ],
            ),
            const Divider(),
            _buildInfoRow('Bill Number', _extractedBill?.id?.toString() ?? 'N/A'),
            _buildInfoRow('Patient Name', _extractedBill!.patientName ?? 'N/A'),
            _buildInfoRow('Date', _extractedBill!.date.toString()),
            _buildInfoRow(
              'Total Amount',
              '₹${_extractedBill!.totalAmount.toStringAsFixed(2)}',
            ),
            const SizedBox(height: 16),
            Text(
              'Items',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            // Removed items list as Bill model doesn't have items property
            const Text('No items available'),
          ],
        ),
      ),
    );
  }

  Widget _buildAdvancedOptions() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[100],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Advanced Scanning Options',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('Image Quality: ${_imageQuality.toInt()}%'),
              Expanded(
                child: Slider(
                  value: _imageQuality,
                  min: 40,
                  max: 100,
                  divisions: 6,
                  label: _imageQuality.toInt().toString(),
                  onChanged: (value) {
                    setState(() {
                      _imageQuality = value;
                    });
                  },
                ),
              ),
            ],
          ),
          SwitchListTile(
            title: const Text('Enhance Image'),
            subtitle: const Text('Apply preprocessing for better OCR results'),
            value: _enhanceImage,
            onChanged: (value) {
              setState(() {
                _enhanceImage = value;
              });
            },
            dense: true,
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (!_isImageSelected) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No image selected',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take Photo'),
              onPressed: _getImageFromCamera,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.photo_library),
              label: const Text('Choose from Gallery'),
              onPressed: _getImageFromGallery,
            ),
          ],
        ),
      );
    }

    if (_isProcessing) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 24),
            Text(
              _processingStatus,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 250,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: _imageFile != null
                ? Image.file(_imageFile!, fit: BoxFit.contain)
                : const Center(child: Text('No image selected')),
          ),
          if (_extractedBill != null) _buildExtractedBillDetails(),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    if (!_isImageSelected || _isProcessing || _extractedBill == null) {
      return const SizedBox.shrink();
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(
                    context,
                    '/bill/edit',
                    arguments: _extractedBill,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                ),
                child: const Text('Edit & Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Bill'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              setState(() {
                _showAdvancedOptions = !_showAdvancedOptions;
              });
            },
          ),
          if (_isImageSelected && !_isProcessing)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  builder: (context) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.camera_alt),
                        title: const Text('Take New Photo'),
                        onTap: () {
                          Navigator.pop(context);
                          _getImageFromCamera();
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.photo_library),
                        title: const Text('Choose from Gallery'),
                        onTap: () {
                          Navigator.pop(context);
                          _getImageFromGallery();
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          if (_showAdvancedOptions) _buildAdvancedOptions(),
          Expanded(child: _buildBody()),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }
}
