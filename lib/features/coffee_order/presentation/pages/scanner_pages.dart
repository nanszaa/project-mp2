import 'package:coffee_shop/features/coffee_order/presentation/providers/coffee_notifier.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScannerPages extends StatefulWidget {
  final CoffeeNotifier notifier;
  const ScannerPages({Key? key, required this.notifier}) : super(key: key);

  @override
  State<ScannerPages> createState() => _ScannerPagesState();
}

class _ScannerPagesState extends State<ScannerPages> {
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  bool _isFlashOn = false;
  bool _isScanning = false; // Flag untuk mencegah scan ganda berturut-turut

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  // Fungsi untuk menangani hasil scan QR Code meja
  Future<void> _handleBarcodeScan(String rawCode) async {
    if (_isScanning || !mounted) return;
    _isScanning = true;

    // Hentikan sementara kamera agar tidak membaca frame berikutnya saat proses API
    await _scannerController.stop();

    await widget.notifier.scanTable(rawCode);

    if (!mounted) return;

    if (widget.notifier.activeTable != null &&
        widget.notifier.errorMessage == null) {
      // Berhasil: kembali ke halaman sebelumnya (HomePages akan otomatis update via ListenableBuilder)
      Navigator.pop(context, widget.notifier.activeTable);
    } else {
      // Gagal / QR tidak valid: tampilkan pesan lalu aktifkan kembali kamera
      final msg = widget.notifier.errorMessage ?? 'QR Code tidak valid. Silakan coba lagi.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );

      _isScanning = false;
      await _scannerController.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Latar Belakang Kamera (Mobile Scanner)
          MobileScanner(
            controller: _scannerController,
            onDetect: (capture) {
              if (_isScanning) return;
              for (final barcode in capture.barcodes) {
                final String? code = barcode.rawValue;
                if (code != null && code.trim().isNotEmpty) {
                  _handleBarcodeScan(code);
                  break;
                }
              }
            },
          ),

          // 2. Lapisan Transparan Gelap di atas kamera
          Container(color: Colors.black.withOpacity(0.4)),

          // 3. Konten / Elemen UI di atas Kamera
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Header Atas
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 18,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'KAMERA AKTIF',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () async {
                          setState(() {
                            _isFlashOn = !_isFlashOn;
                          });
                          await _scannerController.toggleTorch();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _isFlashOn ? Icons.flash_on : Icons.flash_off,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),

                  // Kotak Bingkai Pemindai (Scanner Finder Box)
                  Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.white.withOpacity(0.6),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'Selamat Datang di Kohi Coffee',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Scan barcode di meja Anda untuk mulai memesan langsung tanpa antre dan tanpa registrasi.',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),

                  const Text(
                    'QR Code tertera di plakat meja',
                    style: TextStyle(color: Colors.white60, fontSize: 10),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
