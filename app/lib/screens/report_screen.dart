import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({Key? key}) : super(key: key);

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen>
    with TickerProviderStateMixin {
  String? _selectedIssue;
  bool _photoTaken = false;
  final TextEditingController _descController = TextEditingController();

  // SOS Animation controllers
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _strobeController;
  late Animation<double> _strobeAnimation;

  final List<Map<String, dynamic>> _issues = [
    {
      'icon': Icons.build_rounded,
      'label': 'Truk Rusak',
      'color': AppColors.orange,
    },
    {
      'icon': Icons.traffic_rounded,
      'label': 'Jalan Macet',
      'color': AppColors.orange,
    },
    {
      'icon': Icons.delete_outline_rounded,
      'label': 'TPS Penuh',
      'color': AppColors.orange,
    },
    {
      'icon': Icons.dangerous_rounded,
      'label': 'Kecelakaan',
      'color': AppColors.statusViolation,
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.25,
    ).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeOut));

    _strobeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _strobeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_strobeController);
  }

  @override
  void dispose() {
    _descController.dispose();
    _pulseController.dispose();
    _strobeController.dispose();
    super.dispose();
  }

  void _submitReport() {
    if (_selectedIssue == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih jenis masalah terlebih dahulu.'),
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
          content: Text('Silakan lampirkan foto bukti kejadian.'),
          backgroundColor: AppColors.statusViolation,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16),
        ),
      );
      return;
    }

    // Show success dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        backgroundColor: AppColors.white,
        contentPadding: const EdgeInsets.all(32),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.greenLight,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.green.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.green,
                size: 48,
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Laporan Dikirim',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppColors.slateDark,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Dispatcher DLH telah menerima laporan Anda beserta tag GPS lokasi truk. Tindakan akan segera diproses.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.greyText,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // close dialog
                  Navigator.pop(context); // close screen
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'KEMBALI KE BERANDA',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // SOS Full-screen Siren Simulator (FITUR BARU)
  void _triggerSosSiren() {
    _strobeController.repeat(reverse: true);
    int countdown = 4;
    bool callingComplete = false;

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.95),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            if (!callingComplete && countdown > 0) {
              Future.delayed(const Duration(seconds: 1), () {
                if (context.mounted) {
                  setDialogState(() {
                    countdown -= 1;
                    if (countdown == 0) {
                      callingComplete = true;
                    }
                  });
                }
              });
            }

            return WillPopScope(
              onWillPop: () async => false,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // PULSING RED/BLUE POLICE STROBE LIGHT EFFECT
                  AnimatedBuilder(
                    animation: _strobeAnimation,
                    builder: (context, child) {
                      final isRed = _strobeAnimation.value > 0.5;
                      return Container(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [
                              isRed
                                  ? Colors.red.withOpacity(0.25)
                                  : Colors.blue.withOpacity(0.25),
                              Colors.transparent,
                            ],
                            radius: 1.2,
                          ),
                        ),
                      );
                    },
                  ),

                  // SOS UI Content
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Pulsing Ring for SOS Icon
                          ScaleTransition(
                            scale: _pulseAnimation,
                            child: Container(
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(
                                color: AppColors.statusViolation.withOpacity(
                                  0.15,
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.statusViolation.withOpacity(
                                    0.3,
                                  ),
                                  width: 2,
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: const BoxDecoration(
                                  gradient: AppColors.sosGradient,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.ring_volume_rounded,
                                  color: AppColors.white,
                                  size: 48,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 48),

                          Text(
                            callingComplete
                                ? 'KONEKSI DARURAT BERHASIL'
                                : 'PANGGILAN DARURAT SOS',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2.0,
                              color: AppColors.statusViolation,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            callingComplete
                                ? 'Teknisi dan Bantuan DLH telah diluncurkan ke lokasi GPS Anda.'
                                : 'Menghubungi Pusat Dispatcher Utama DLH Jakarta...\n(Menyinkronkan GPS Truk)',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.white,
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                              decoration: TextDecoration.none,
                            ),
                          ),

                          const SizedBox(height: 48),
                          // Countdown or confirmation message
                          if (!callingComplete) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: AppColors.white.withOpacity(0.15),
                                ),
                              ),
                              child: Text(
                                'Sambungan Otomatis: $countdown detik',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.white,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ] else ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.green.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.green),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.green,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Tim Penyelamat Menuju Lokasi',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.green,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 80),
                          // Close / Cancel Button
                          SizedBox(
                            width: 200,
                            height: 48,
                            child: OutlinedButton(
                              onPressed: () {
                                _strobeController.stop();
                                Navigator.pop(context);
                              },
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: AppColors.white,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                callingComplete ? 'KEMBALI' : 'BATALKAN SOS',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _simulatePhotoCapture() {
    setState(() {
      _photoTaken = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Foto insiden berhasil diambil.'),
        backgroundColor: AppColors.green,
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgGrey,
      appBar: AppBar(
        title: const Text(
          'Lapor Masalah',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5),
        ),
        automaticallyImplyLeading: false,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderGrey),
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.slateDark,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Prominent SOS Alarm Card (FITUR BARU)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: AppColors.sosGradient,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.statusViolation.withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.dangerous_rounded,
                      color: AppColors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'DARURAT / KRITIS?',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                            letterSpacing: 0.5,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Kecelakaan, mogok total, atau ban pecah di jalan.',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 11,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _triggerSosSiren,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.statusViolation,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'SOS 🚨',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Form Title
            const Text(
              'Pilih Jenis Masalah',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 15,
                color: AppColors.slateDark,
              ),
            ),
            const SizedBox(height: 14),

            // Issues Grid
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _issues.map((issue) {
                final isSelected = _selectedIssue == issue['label'];
                return InkWell(
                  onTap: () => setState(() => _selectedIssue = issue['label']),
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.slateDark : AppColors.white,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.slateDark
                            : AppColors.borderGrey,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.slateDark.withOpacity(0.15),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          issue['icon'],
                          size: 20,
                          color: isSelected ? AppColors.orange : issue['color'],
                        ),
                        const SizedBox(width: 10),
                        Text(
                          issue['label'],
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.white
                                : AppColors.slateDark,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Photo Attachment Section
            const Text(
              'Foto Bukti Kejadian',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 15,
                color: AppColors.slateDark,
              ),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: _simulatePhotoCapture,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 150,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: _photoTaken ? AppColors.green : AppColors.borderGrey,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.01),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: _photoTaken
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(
                                  Icons.photo_library_rounded,
                                  size: 54,
                                  color: AppColors.green,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Foto Tersimpan',
                                  style: TextStyle(
                                    color: AppColors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            right: 12,
                            top: 12,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: AppColors.green,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: AppColors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo_rounded,
                            color: AppColors.orange,
                            size: 40,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Tap untuk mengambil foto kejadian',
                            style: TextStyle(
                              color: AppColors.greyText,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Format JPG/PNG maks 5MB',
                            style: TextStyle(
                              color: AppColors.greyText,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 32),

            // Additional Description
            const Text(
              'Keterangan Tambahan',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 15,
                color: AppColors.slateDark,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _descController,
              maxLines: 4,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.slateDark,
              ),
              decoration: InputDecoration(
                hintText:
                    'Jelaskan kondisi detail masalah di sini (contoh: as roda patah, mogok dekat jembatan, dll)...',
                fillColor: AppColors.white,
              ),
            ),
            const SizedBox(height: 40),

            // Submit Button
            Container(
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: AppColors.primaryGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.orange.withOpacity(0.35),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _submitReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'KIRIM LAPORAN KE PUSAT',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        color: AppColors.white,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.send_rounded, color: AppColors.white, size: 16),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}
