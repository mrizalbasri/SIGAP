import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'main_navigation.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController _truckIdController = TextEditingController();
  bool _isLoading = false;
  bool _photoTaken = false;

  // Face scanning animation controller
  late AnimationController _scanController;
  late Animation<double> _scanAnimation;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scanController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _truckIdController.dispose();
    _scanController.dispose();
    super.dispose();
  }

  void _showFaceScannerDialog() {
    _scanController.repeat(reverse: true);
    bool scanComplete = false;
    double scanProgress = 0.0;

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'FaceScanner',
      barrierColor: AppColors.slateDark.withOpacity(0.85),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            // Trigger auto-complete simulation after 3 seconds
            if (!scanComplete && scanProgress == 0.0) {
              scanProgress = 0.1;
              Future.delayed(const Duration(milliseconds: 800), () {
                if (context.mounted) setDialogState(() => scanProgress = 0.5);
              });
              Future.delayed(const Duration(milliseconds: 1800), () {
                if (context.mounted) setDialogState(() => scanProgress = 0.9);
              });
              Future.delayed(const Duration(milliseconds: 2800), () {
                if (context.mounted) {
                  setDialogState(() {
                    scanComplete = true;
                    scanProgress = 1.0;
                  });
                  Future.delayed(const Duration(milliseconds: 1000), () {
                    if (context.mounted) {
                      Navigator.pop(context);
                      setState(() {
                        _photoTaken = true;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Verifikasi wajah sukses! Shift siap dimulai.',
                          ),
                          backgroundColor: AppColors.green,
                          behavior: SnackBarBehavior.floating,
                          margin: EdgeInsets.all(16),
                        ),
                      );
                    }
                  });
                }
              });
            }

            return WillPopScope(
              onWillPop: () async => false,
              child: Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 32),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 30,
                        offset: const Offset(0, 15),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Face Verification',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.slateDark,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              _scanController.stop();
                              Navigator.pop(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.bgGrey,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 16,
                                color: AppColors.greyText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Scanner Area
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          color: AppColors.slateDark.withOpacity(0.05),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: scanComplete
                                ? AppColors.green
                                : AppColors.orange.withOpacity(0.5),
                            width: 3,
                          ),
                        ),
                        child: ClipOval(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Selfie/Face outline dummy
                              Icon(
                                Icons.face_rounded,
                                size: 140,
                                color: scanComplete
                                    ? AppColors.green.withOpacity(0.2)
                                    : AppColors.orange.withOpacity(0.15),
                              ),
                              if (!scanComplete) ...[
                                // Laser scan line
                                AnimatedBuilder(
                                  animation: _scanAnimation,
                                  builder: (context, child) {
                                    return Positioned(
                                      top: 200 * _scanAnimation.value - 2,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: AppColors.orange,
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.orange
                                                  .withOpacity(0.8),
                                              blurRadius: 12,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                // Scanning grid effect
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      colors: [
                                        Colors.transparent,
                                        AppColors.orange.withOpacity(0.05),
                                      ],
                                    ),
                                  ),
                                ),
                              ] else
                                Container(
                                  color: AppColors.green.withOpacity(0.05),
                                  child: const Center(
                                    child: Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColors.green,
                                      size: 80,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Status Text
                      Text(
                        scanComplete
                            ? 'VERIFIKASI SELESAI'
                            : 'MEMINDAI WAJAH... ${(scanProgress * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: scanComplete
                              ? AppColors.green
                              : AppColors.orange,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        scanComplete
                            ? 'Identitas pengemudi cocok.'
                            : 'Posisikan wajah Anda di dalam lingkaran.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.greyText,
                          fontWeight: FontWeight.normal,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Custom Linear progress bar
                      Container(
                        height: 6,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.bgGrey,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: scanProgress,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: scanComplete
                                  ? AppColors.greenGradient
                                  : AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _startShift() async {
    if (_truckIdController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID Truk tidak boleh kosong.'),
          backgroundColor: AppColors.statusViolation,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16),
        ),
      );
      return;
    }
    if (!_photoTaken) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan verifikasi wajah terlebih dahulu.'),
          backgroundColor: AppColors.statusViolation,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              MainNavigation(truckId: _truckIdController.text.toUpperCase()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgGrey,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Curve / Header with gradient
            Container(
              padding: const EdgeInsets.only(
                top: 80,
                bottom: 48,
                left: 32,
                right: 32,
              ),
              decoration: const BoxDecoration(
                gradient: AppColors.darkGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: Column(
                children: [
                  // Sleek futuristic icon
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppColors.white.withOpacity(0.15),
                        width: 1.5,
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.local_shipping_rounded,
                        color: AppColors.orange,
                        size: 38,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'SIGAP Mobile',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sistem Informasi Gerakan Armada Pengangkut',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.greyText.withOpacity(0.8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Login Content Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Form Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.slateDark.withOpacity(0.04),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Mulai Tugas Harian',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.slateDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Masukkan ID Kendaraan dan verifikasi wajah untuk mengaktifkan pelacakan GPS.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.greyText,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ID Truk Input
                        const Text(
                          'ID Truk / Plat Nomor',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.slateDark,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _truckIdController,
                          textCapitalization: TextCapitalization.characters,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.slateDark,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Contoh: B-1234-DLH',
                            prefixIcon: const Icon(
                              Icons.badge_outlined,
                              color: AppColors.orange,
                            ),
                            fillColor: AppColors.bgGrey.withOpacity(0.5),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Face Verification Card trigger
                        const Text(
                          'Verifikasi Identitas',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.slateDark,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: _showFaceScannerDialog,
                          borderRadius: BorderRadius.circular(20),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.symmetric(
                              vertical: 20,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: _photoTaken
                                  ? AppColors.greenLight
                                  : AppColors.orangeLight.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _photoTaken
                                    ? AppColors.green
                                    : AppColors.orange.withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: _photoTaken
                                        ? AppColors.green
                                        : AppColors.orange,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _photoTaken
                                        ? Icons.face_retouching_natural_rounded
                                        : Icons.camera_front_rounded,
                                    color: AppColors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _photoTaken
                                            ? 'Wajah Terverifikasi'
                                            : 'Pindai Wajah Anda',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: _photoTaken
                                              ? AppColors.green
                                              : AppColors.slateDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _photoTaken
                                            ? 'Pengemudi: Sigap Driver - Cocok'
                                            : 'Tekan untuk melakukan scan selfie',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: _photoTaken
                                              ? AppColors.green.withOpacity(0.8)
                                              : AppColors.greyText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  _photoTaken
                                      ? Icons.check_circle_rounded
                                      : Icons.arrow_forward_ios_rounded,
                                  color: _photoTaken
                                      ? AppColors.green
                                      : AppColors.greyText,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Start Shift Button with Premium Gradient
                  Container(
                    height: 58,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: _isLoading ? null : AppColors.primaryGradient,
                      boxShadow: [
                        if (!_isLoading)
                          BoxShadow(
                            color: AppColors.orange.withOpacity(0.35),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _startShift,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'MULAI SHIFT TUGAS',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.1,
                                    color: AppColors.white,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: AppColors.white,
                                  size: 20,
                                ),
                              ],
                            ),
                    ),
                  ),

                  // App Version Footer
                  const SizedBox(height: 48),
                  Center(
                    child: Text(
                      'SIGAP Mobile Driver • v1.4.0',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.greyText.withOpacity(0.6),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
