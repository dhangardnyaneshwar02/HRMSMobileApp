import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/Routes/app_routes.dart';
import '../../core/Theme/app_colors.dart';
import 'controller/asset_controller.dart';

class AssetScanScreen extends StatefulWidget {
  const AssetScanScreen({super.key});

  @override
  State<AssetScanScreen> createState() => _AssetScanScreenState();
}

class _AssetScanScreenState extends State<AssetScanScreen> {
  final AssetController controller = Get.find<AssetController>();
  final MobileScannerController scannerController = MobileScannerController();
  bool _isProcessing = false;
  bool _torchOn = false;
  String? _detectedCode;

  @override
  void dispose() {
    scannerController.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    if (capture.barcodes.isEmpty) return;

    final String? code = capture.barcodes.first.rawValue;
    if (code == null || code.isEmpty) return;

    setState(() {
      _isProcessing = true;
      _detectedCode = code;
    });
    scannerController.stop();

    // GET $base/api/scanner/asset/{code}
    await controller.fetchAssetByCode(code);

    if (!mounted) return;

    if (controller.scannedAsset.value != null) {
      Get.toNamed(AppRoutes.assetScanResult)?.then((_) {
        setState(() {
          _isProcessing = false;
          _detectedCode = null;
        });
        scannerController.start();
      });
    } else {
      Get.snackbar(
        "Not Found",
        controller.errorMessage.value.isNotEmpty
            ? controller.errorMessage.value
            : "Asset not found for code: $code",
        snackPosition: SnackPosition.BOTTOM,
      );
      setState(() {
        _isProcessing = false;
        _detectedCode = null;
      });
      scannerController.start();
    }
  }

  Widget _cornerFrame() {
    return SizedBox(
      width: 250,
      height: 250,
      child: Stack(
        children: [
          for (final alignment in [
            Alignment.topLeft,
            Alignment.topRight,
            Alignment.bottomLeft,
            Alignment.bottomRight,
          ])
            Align(alignment: alignment, child: _corner(alignment)),
          if (_detectedCode != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  _detectedCode!,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _corner(Alignment alignment) {
    final isTop = alignment == Alignment.topLeft || alignment == Alignment.topRight;
    final isLeft = alignment == Alignment.topLeft || alignment == Alignment.bottomLeft;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        border: Border(
          top: isTop ? const BorderSide(color: Color(0xFF34C759), width: 4) : BorderSide.none,
          bottom: !isTop ? const BorderSide(color: Color(0xFF34C759), width: 4) : BorderSide.none,
          left: isLeft ? const BorderSide(color: Color(0xFF34C759), width: 4) : BorderSide.none,
          right: !isLeft ? const BorderSide(color: Color(0xFF34C759), width: 4) : BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Scan Asset"),
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: Stack(
        children: [
          MobileScanner(controller: scannerController, onDetect: _onDetect),

          const Positioned(
            top: 16,
            left: 0,
            right: 0,
            child: Text(
              "Align QR/Barcode within the frame",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            ),
          ),

          Center(child: _cornerFrame()),

          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator(color: Colors.white)),
            ),

          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _circleButton(
                  icon: _torchOn ? Icons.flash_on : Icons.flash_off,
                  onTap: () {
                    scannerController.toggleTorch();
                    setState(() => _torchOn = !_torchOn);
                  },
                ),
                const SizedBox(width: 40),
                _circleButton(
                  icon: Icons.photo_library_outlined,
                  onTap: () {
                    // TODO: wire gallery/image-picker based QR scanning if needed.
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 52,
        height: 52,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.black87),
      ),
    );
  }
}