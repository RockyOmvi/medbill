import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/domain/models/bill.dart';
import '../../providers/scanner_providers.dart';
import '../../../bills/providers/bills_provider.dart';

class ScannerPage extends ConsumerStatefulWidget {
  const ScannerPage({super.key});

  @override
  ConsumerState<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends ConsumerState<ScannerPage> {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  String? _imagePath;
  TextRecognizer? _textRecognizer;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _textRecognizer = TextRecognizer();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _controller = CameraController(
      cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
    );

    await _controller!.initialize();
    if (mounted) {
      setState(() {
        _isCameraInitialized = true;
      });
    }
  }

  Future<void> _processImage(String imagePath) async {
    setState(() {
      _isProcessing = true;
    });

    try {
      final analysis = await ref.read(billAnalysisProvider(imagePath).future);
      final validation = await ref.read(billValidationProvider(analysis).future);
      
      if (mounted) {
        _showResultsDialog(analysis, validation);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error processing image: $e')),
        );
      }
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      await _processImage(image.path);
    }
  }

  void _showResultsDialog(Map<String, dynamic> analysis, String validation) {
    final billDetails = analysis['bill_details'] as Map<String, dynamic>;
    final isDistributor = analysis['is_distributor_bill'] as bool;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Scan Results'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Bill Type: ${isDistributor ? "Distributor" : "Patient"}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text('Date: ${billDetails['bill_date']}'),
              Text('Total Amount: ₹${billDetails['total_amount']}'),
              if (billDetails['adjusted_amount'] != null)
                Text('Adjusted Amount: ₹${billDetails['adjusted_amount']}'),
              if (billDetails['adjustment_note'] != null)
                Text('Adjustment Note: ${billDetails['adjustment_note']}'),
              const SizedBox(height: 16),
              const Text('Validation:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(validation),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () async {
              // Create bill
              final billsNotifier = ref.read(billsProvider.notifier);

              final currentStore = await ref.read(currentStoreProvider.future);
              if (currentStore == null) {
                if (mounted) {
                  final messenger = ScaffoldMessenger.of(context);
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Please set up your store first')),
                  );
                }
                return;
              }

              final bill = Bill(
                storeId: currentStore.id!,
                date: DateTime.parse(billDetails['bill_date']),
                totalAmount: billDetails['total_amount'],
                adjustedAmount: billDetails['adjusted_amount'],
                adjustmentNote: billDetails['adjustment_note'],
                type: isDistributor ? BillType.distributor : BillType.patient,
                billNumber: billDetails['bill_number'],
                imagePath: _imagePath,
                patientName: isDistributor ? null : analysis['patient_name'],
                distributorName: isDistributor ? analysis['distributor_name'] : null,
              );

              final navigator = Navigator.of(context);
              final router = GoRouter.of(context);
              await billsNotifier.addBill(bill);
              if (mounted) {
                navigator.pop(); // Close dialog
                router.go('/');
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    _textRecognizer?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Bill'),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_library),
            onPressed: _isProcessing ? null : _pickImage,
          ),
        ],
      ),
      body: Stack(
        children: [
          CameraPreview(_controller!),
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isProcessing
            ? null
            : () async {
                try {
                  final image = await _controller!.takePicture();
                  await _processImage(image.path);
                } catch (e) {
                  if (mounted) {
                    final messenger = ScaffoldMessenger.of(context);
                    messenger.showSnackBar(
                      SnackBar(content: Text('Error taking picture: $e')),
                    );
                  }
                }
              },
        child: Icon(_isProcessing ? Icons.hourglass_empty : Icons.camera),
      ),
    );
  }
}