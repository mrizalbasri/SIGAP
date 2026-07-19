import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:ui';
import '../theme/app_colors.dart';

class TpsCheckpoint {
  final String name;
  final String address;
  String status; // 'completed', 'active', 'pending'
  final double distance; // in km
  final double wasteVolume; // in tons
  final int reward; // in IDR
  final double lat;
  final double lng;

  TpsCheckpoint({
    required this.name,
    required this.address,
    required this.status,
    required this.distance,
    required this.wasteVolume,
    required this.reward,
    required this.lat,
    required this.lng,
  });
}

class RouteScreen extends StatefulWidget {
  const RouteScreen({Key? key}) : super(key: key);

  @override
  State<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends State<RouteScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  bool _isSimulating = false;
  int _activeViewIndex = 0; // 0 for Map, 1 for Checkpoints

  // Interactive waste collection metrics state
  double _currentWeight = 1.2;
  int _totalIncentive = 70000;
  int _completedCount = 2;

  // Automation flags
  bool _isLoadingGarbage = false;
  String _loadingTpsName = '';
  final Set<int> _autoProcessedCheckpoints = {};
  final MapController _mapController = MapController();
  late final List<LatLng> _routePoints;

  late List<TpsCheckpoint> _checkpoints;

  @override
  void initState() {
    super.initState();

    // Initialize interactive checkpoints
    _checkpoints = [
      TpsCheckpoint(
        name: 'TPS Cakung A',
        address: 'Jl. Raya Bekasi KM 21',
        status: 'completed',
        distance: 0.0,
        wasteVolume: 0.6,
        reward: 35000,
        lat: -6.1872,
        lng: 106.9449,
      ),
      TpsCheckpoint(
        name: 'TPS Cakung B',
        address: 'Samping Pasar Cakung',
        status: 'completed',
        distance: 0.0,
        wasteVolume: 0.6,
        reward: 35000,
        lat: -6.1861,
        lng: 106.9532,
      ),
      TpsCheckpoint(
        name: 'TPS Pulogebang',
        address: 'Kawasan Terminal Pulogebang',
        status: 'active',
        distance: 1.8,
        wasteVolume: 0.8,
        reward: 45000,
        lat: -6.2038,
        lng: 106.9487,
      ),
      TpsCheckpoint(
        name: 'TPS Klender',
        address: 'Dekat Stasiun Klender',
        status: 'pending',
        distance: 3.4,
        wasteVolume: 1.2,
        reward: 60000,
        lat: -6.2176,
        lng: 106.9081,
      ),
      TpsCheckpoint(
        name: 'TPST Bantar Gebang',
        address:
            'RT.002/RW.005, Ciketing Udik, Kec. Bantar Gebang, Kota Bks, Jawa Barat 17153',
        status: 'pending',
        distance: 5.2,
        wasteVolume: 1.0,
        reward: 50000,
        lat: -6.3493891,
        lng: 106.9973779,
      ),
    ];

    _routePoints = [
      LatLng(_checkpoints.first.lat, _checkpoints.first.lng),
      LatLng(_checkpoints.last.lat, _checkpoints.last.lng),
    ];

    // Standard animation running from 0.0 to 1.0 representing route completion
    // The animation starts from 0.22 because checkpoints index 0 and 1 are already completed.
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..value = 0.22;

    _animController.addListener(() {
      setState(() {});

      double val = _animController.value;

      // --- AUTOMATION TRIGGERS ---
      // Checkpoint 2 (TPS Pulogebang) at progress 0.45
      if (val >= 0.45 &&
          val < 0.48 &&
          _checkpoints[2].status == 'active' &&
          !_autoProcessedCheckpoints.contains(2)) {
        _triggerAutoLoad(2);
      }
      // Checkpoint 3 (TPS Klender) at progress 0.72
      else if (val >= 0.72 &&
          val < 0.75 &&
          _checkpoints[3].status == 'active' &&
          !_autoProcessedCheckpoints.contains(3)) {
        _triggerAutoLoad(3);
      }
      // Checkpoint 4 (TPST Bantar Gebang) at progress 0.98 (End of route)
      else if (val >= 0.97 &&
          _checkpoints[4].status == 'active' &&
          !_autoProcessedCheckpoints.contains(4)) {
        _triggerAutoLoad(4);
      }

      if (_animController.isCompleted) {
        setState(() {
          _isSimulating = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // CORE AUTOMATION ROUTINE
  void _triggerAutoLoad(int index) {
    _animController.stop();
    _autoProcessedCheckpoints.add(index);

    setState(() {
      _isSimulating = false;
      _isLoadingGarbage = true;
      _loadingTpsName = _checkpoints[index].name;
    });

    // Simulate 3 seconds garbage loading at the checkpoint
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      setState(() {
        _isLoadingGarbage = false;

        // Mark checkpoint completed
        _checkpoints[index].status = 'completed';
        _currentWeight += _checkpoints[index].wasteVolume;
        _totalIncentive += _checkpoints[index].reward;
        _completedCount += 1;

        // Set next checkpoint as active
        if (index + 1 < _checkpoints.length) {
          _checkpoints[index + 1].status = 'active';
        }
      });

      // Check if all completed
      bool allCompleted = _checkpoints.every((cp) => cp.status == 'completed');

      if (allCompleted) {
        _showRouteCompletedDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_checkpoints[index].name} Terangkut! Truk melanjutkan perjalanan otomatis...',
            ),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
          ),
        );

        // Auto resume driving to next checkpoint
        if (mounted) {
          setState(() {
            _isSimulating = true;
            _animController.forward(from: _animController.value);
          });
        }
      }
    });
  }

  void _toggleSimulation() {
    setState(() {
      _isSimulating = !_isSimulating;
      if (_isSimulating) {
        _animController.forward(from: _animController.value);
      } else {
        _animController.stop();
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isSimulating
              ? 'Pelacakan GPS aktif! Truk berjalan otomatis ke TPS Pulogebang...'
              : 'Navigasi GPS dijeda.',
        ),
        backgroundColor: _isSimulating ? AppColors.green : AppColors.orange,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _markCollectionComplete(int index) {
    if (_checkpoints[index].status != 'active') return;
    _triggerAutoLoad(index);
  }

  void _fitMapToRoute() {
    if (_routePoints.isEmpty) return;
    final bounds = LatLngBounds.fromPoints(_routePoints);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.fromLTRB(32, 140, 32, 220),
      ),
    );
  }

  List<Polyline> _buildRoutePolyline() {
    if (_routePoints.length < 2) return [];
    return [
      Polyline(points: _routePoints, color: AppColors.green, strokeWidth: 4),
    ];
  }

  List<Marker> _buildRouteMarkers() {
    return _checkpoints.map((cp) {
      final isCompleted = cp.status == 'completed';
      final isActive = cp.status == 'active';
      final Color markerColor = isCompleted
          ? AppColors.green
          : (isActive ? AppColors.orange : AppColors.greyText);

      return Marker(
        point: LatLng(cp.lat, cp.lng),
        width: 42,
        height: 42,
        child: Container(
          decoration: BoxDecoration(
            color: markerColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: markerColor.withOpacity(0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.place_rounded,
            color: AppColors.white,
            size: 22,
          ),
        ),
      );
    }).toList();
  }

  Widget _buildMapBackground() {
    if (_routePoints.isEmpty) {
      return Container(
        color: AppColors.bgGrey,
        child: const Center(
          child: Text(
            'Belum ada rute',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.greyText,
            ),
          ),
        ),
      );
    }

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _routePoints.first,
        initialZoom: 13,
        onMapReady: _fitMapToRoute,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.sigap.app',
          maxZoom: 19,
        ),
        PolylineLayer(polylines: _buildRoutePolyline()),
        MarkerLayer(markers: _buildRouteMarkers()),
        RichAttributionWidget(
          attributions: [TextSourceAttribution('OpenStreetMap contributors')],
        ),
      ],
    );
  }

  void _showRouteCompletedDialog() {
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
                Icons.stars_rounded,
                color: AppColors.green,
                size: 54,
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Tugas Rute Selesai!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppColors.slateDark,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Luar biasa! Seluruh TPS selesai terangkut secara otomatis.\n\nTotal Sampah: ${_currentWeight.toStringAsFixed(1)} Ton\nTotal Insentif: ${_totalIncentive.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.greyText,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // close dialog
                  Navigator.pop(context); // return to home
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

  Widget _buildTpsItem(TpsCheckpoint cp, int index) {
    bool isCompleted = cp.status == 'completed';
    bool isActive = cp.status == 'active';

    Color accentColor = isCompleted
        ? AppColors.green
        : (isActive ? AppColors.orange : AppColors.greyText.withOpacity(0.4));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // TimeLine indicator
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppColors.green
                    : (isActive ? AppColors.orangeLight : AppColors.bgGrey),
                shape: BoxShape.circle,
                border: Border.all(color: accentColor, width: isActive ? 3 : 2),
              ),
              child: Center(
                child: isCompleted
                    ? const Icon(Icons.check, size: 18, color: AppColors.white)
                    : Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isActive
                              ? AppColors.orange
                              : AppColors.greyText,
                        ),
                      ),
              ),
            ),
            if (index != _checkpoints.length - 1)
              Container(
                width: 3,
                height: 100,
                color: isCompleted ? AppColors.green : AppColors.borderGrey,
              ),
          ],
        ),
        const SizedBox(width: 16),

        // Checkpoint Info Card
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 24),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(24),
              border: isActive
                  ? Border.all(
                      color: AppColors.orange.withOpacity(0.3),
                      width: 1.5,
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color: accentColor.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      cp.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: isCompleted
                            ? AppColors.greyText
                            : AppColors.slateDark,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? AppColors.greenLight
                            : (isActive
                                  ? AppColors.orangeLight
                                  : AppColors.bgGrey),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isCompleted
                            ? 'Terangkut'
                            : (isActive ? 'Kunjungi' : 'Menunggu'),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  cp.address,
                  style: const TextStyle(
                    color: AppColors.greyText,
                    fontSize: 13,
                  ),
                ),
                const Divider(height: 24, thickness: 0.8),
                Row(
                  children: [
                    Icon(
                      Icons.scale_rounded,
                      size: 16,
                      color: accentColor.withOpacity(0.8),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${cp.wasteVolume} Ton Sampah',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isCompleted
                            ? AppColors.greyText
                            : AppColors.slateDark,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.payments_rounded,
                      size: 16,
                      color: accentColor.withOpacity(0.8),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '' +
                          cp.reward.toString().replaceAllMapped(
                            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                            (Match m) => '${m[1]}.',
                          ),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isCompleted
                            ? AppColors.greyText
                            : AppColors.slateDark,
                      ),
                    ),
                  ],
                ),

                // Confirm action button for active checkpoint
                if (isActive) ...[
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => _markCollectionComplete(index),
                      icon: const Icon(Icons.autorenew_rounded, size: 18),
                      label: const Text(
                        'ANGKUT MANUAL DI SINI',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 3,
                        shadowColor: AppColors.green.withOpacity(0.3),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    TpsCheckpoint? activeCp;
    try {
      activeCp = _checkpoints.firstWhere((cp) => cp.status == 'active');
    } catch (_) {
      activeCp = null;
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Navigasi Rute DLH',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: true,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.85),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.slateDark,
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // MAP BACKGROUND
          Positioned.fill(
            child: IgnorePointer(
              ignoring: _activeViewIndex != 0,
              child: Opacity(
                opacity: _activeViewIndex == 0 ? 1.0 : 0.08,
                child: _buildMapBackground(),
              ),
            ),
          ),

          // BLUR ELEMENT FOR CHECKPOINT LIST
          if (_activeViewIndex == 1)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Container(color: AppColors.bgGrey.withOpacity(0.85)),
              ),
            ),

          // VIEW CONTAINER
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 48), // push below AppBar
                // View Selector Toggle Tabs
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _activeViewIndex = 0),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _activeViewIndex == 0
                                    ? AppColors.slateDark
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.map_rounded,
                                      size: 18,
                                      color: _activeViewIndex == 0
                                          ? AppColors.white
                                          : AppColors.greyText,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Simulasi Peta',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: _activeViewIndex == 0
                                            ? AppColors.white
                                            : AppColors.greyText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _activeViewIndex = 1),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _activeViewIndex == 1
                                    ? AppColors.slateDark
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.format_list_bulleted_rounded,
                                      size: 18,
                                      color: _activeViewIndex == 1
                                          ? AppColors.white
                                          : AppColors.greyText,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Timeline TPS',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: _activeViewIndex == 1
                                            ? AppColors.white
                                            : AppColors.greyText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // CONTENT AREA
                Expanded(
                  child: _activeViewIndex == 0
                      ? _buildMapViewContent(activeCp)
                      : _buildCheckpointsViewContent(),
                ),
              ],
            ),
          ),

          // --- GARBAGE LOADING OVERLAY ---
          if (_isLoadingGarbage)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  color: AppColors.slateDark.withOpacity(0.8),
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 40),
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Rotating indicator with pulse
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.greenLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: SizedBox(
                                width: 44,
                                height: 44,
                                child: CircularProgressIndicator(
                                  color: AppColors.green,
                                  strokeWidth: 4,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'PROSES TIMBANG & ANGKUT',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                              color: AppColors.green,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _loadingTpsName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.slateDark,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Sampah sedang diangkut dan ditimbang di timbangan armada...',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.greyText,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // MAP VIEW OVERLAYS
  Widget _buildMapViewContent(TpsCheckpoint? activeCp) {
    // Calculate distance and ETA dynamically based on animation progress
    double baseDistance = activeCp != null ? activeCp.distance : 0.0;
    double animatedDistanceLeft =
        baseDistance - (_animController.value * baseDistance);
    if (animatedDistanceLeft < 0) animatedDistanceLeft = 0;

    return Stack(
      children: [
        // Floating glassmorphic active target card
        Positioned(
          top: 12,
          left: 24,
          right: 24,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.white.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: activeCp != null
                    ? Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.place_rounded,
                                      color: AppColors.orange,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'TUJUAN TUGAS BERIKUTNYA',
                                      style: TextStyle(
                                        color: AppColors.greyText.withOpacity(
                                          0.8,
                                        ),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  activeCp.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 20,
                                    color: AppColors.slateDark,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.greenLight,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${animatedDistanceLeft.toStringAsFixed(1)} km tersisa',
                                    style: const TextStyle(
                                      color: AppColors.green,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.orange.withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Column(
                              children: [
                                Text(
                                  'ETA',
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  '10:45',
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : const Center(
                        child: Text(
                          'Semua tugas rute selesai.',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.green,
                            fontSize: 16,
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),

        // Bottom Controls Overlay
        Positioned(
          bottom: 24,
          left: 24,
          right: 24,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Mini Live stats bar
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.slateDark,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.scale_rounded,
                      color: AppColors.orange,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Muatan: ${_currentWeight.toStringAsFixed(1)} Ton',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Map simulator play/pause action button
              if (activeCp != null)
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: _isSimulating ? null : AppColors.primaryGradient,
                    color: _isSimulating ? AppColors.slateDark : null,
                    boxShadow: [
                      BoxShadow(
                        color:
                            (_isSimulating
                                    ? AppColors.slateDark
                                    : AppColors.orange)
                                .withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _toggleSimulation,
                    icon: Icon(
                      _isSimulating
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: AppColors.white,
                    ),
                    label: Text(
                      _isSimulating
                          ? 'JEDA PELACAKAN GPS'
                          : 'MULAI JALAN OTOMATIS',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.white,
                        letterSpacing: 0.5,
                        fontSize: 13,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  // TIMELINE/CHECKPOINT LIST VIEW
  Widget _buildCheckpointsViewContent() {
    return Column(
      children: [
        // Live Capacity Mini Header
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.01),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MUATAN TRUK SAAT INI',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.greyText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_currentWeight.toStringAsFixed(1)} Ton / 5.0 Ton',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: AppColors.slateDark,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'KEMAJUAN CHECKPOINT',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.greyText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$_completedCount dari ${_checkpoints.length} Selesai',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: AppColors.green,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // List checkpoints
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: _checkpoints.length,
            itemBuilder: (context, index) {
              return _buildTpsItem(_checkpoints[index], index);
            },
          ),
        ),
      ],
    );
  }
}
