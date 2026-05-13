import 'package:flutter/material.dart';
import 'package:ar_flutter_plugin/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin/datatypes/node_types.dart';
import 'package:ar_flutter_plugin/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin/models/ar_anchor.dart';
import 'package:ar_flutter_plugin/models/ar_hittest_result.dart';
import 'package:ar_flutter_plugin/models/ar_node.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;
import '../models/ar_object.dart';
import '../theme/app_theme.dart';

class ARScreen extends StatefulWidget {
  const ARScreen({super.key});

  @override
  State<ARScreen> createState() => _ARScreenState();
}

class _ARScreenState extends State<ARScreen> {
  ARSessionManager? arSessionManager;
  ARObjectManager? arObjectManager;
  ARAnchorManager? arAnchorManager;

  final List<ARNode> _placedNodes = [];
  final List<ARAnchor> _placedAnchors = [];

  int _selectedObjectIndex = 0;
  bool _isPlaneDetected = false;
  bool _hasPlacedObject = false;
  bool _showHint = true;

  @override
  void dispose() {
    arSessionManager?.dispose();
    super.dispose();
  }

  void _onARViewCreated(
    ARSessionManager sessionManager,
    ARObjectManager objectManager,
    ARAnchorManager anchorManager,
    ARLocationManager locationManager,
  ) {
    arSessionManager = sessionManager;
    arObjectManager = objectManager;
    arAnchorManager = anchorManager;

    arSessionManager!.onInitialize(
      showFeaturePoints: false,
      showPlanes: true,
      customPlaneTexturePath: null,
      showWorldOrigin: false,
    );
    arObjectManager!.onInitialize();

    // Düzlem algılandığında
    arSessionManager!.onPlaneOrPointTap = (List<ARHitTestResult> results) =>
        _onPlaneTapped(results);
  }

  Future<void> _onPlaneTapped(List<ARHitTestResult> results) async {
    if (results.isEmpty) return;
    if (!_isPlaneDetected) setState(() => _isPlaneDetected = true);

    // Önceki nesneleri temizle
    for (final node in _placedNodes) {
      arObjectManager!.removeNode(node);
    }
    for (final anchor in _placedAnchors) {
      arAnchorManager!.removeAnchor(anchor);
    }
    _placedNodes.clear();
    _placedAnchors.clear();

    // İlk geçerli düzlem sonucunu al
    final hit = results.firstWhere(
      (r) => r.type == ARHitTestResultType.plane,
      orElse: () => results.first,
    );

    final selectedObj = arObjects[_selectedObjectIndex];

    // Anchor oluştur
    final anchor = ARPlaneAnchor(transformation: hit.worldTransform);
    final didAddAnchor = await arAnchorManager!.addAnchor(anchor);
    if (didAddAnchor != true) return;
    _placedAnchors.add(anchor);

    // 3D node oluştur
    final node = ARNode(
      type: NodeType.webGLB,
      uri: selectedObj.modelUrl,
      scale: selectedObj.scale,
      position: Vector3(0.0, 0.0, 0.0),
      rotation: Vector4(1.0, 0.0, 0.0, 0.0),
      name: 'ar_object_$_selectedObjectIndex',
    );

    final didAddNode = await arObjectManager!.addNode(
      node,
      planeAnchor: anchor,
    );
    if (didAddNode == true) {
      _placedNodes.add(node);
      setState(() {
        _hasPlacedObject = true;
        _showHint = false;
      });
      _showObjectInfo(selectedObj);
    }
  }

  void _showObjectInfo(ArObject obj) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Text(obj.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                obj.description,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xDD141927),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _clearAll() {
    for (final node in _placedNodes) {
      arObjectManager?.removeNode(node);
    }
    for (final anchor in _placedAnchors) {
      arAnchorManager?.removeAnchor(anchor);
    }
    _placedNodes.clear();
    _placedAnchors.clear();
    setState(() {
      _hasPlacedObject = false;
      _showHint = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // AR Kamera görünümü
          ARView(
            onARViewCreated: _onARViewCreated,
            planeDetectionConfig: PlaneDetectionConfig.horizontalAndVertical,
          ),

          // Üst bar
          SafeArea(child: _buildTopBar(context)),

          // Alt nesne seçici panel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomPanel(context),
          ),

          // Orta ipucu mesajı
          if (_showHint) Center(child: _buildHintOverlay(context)),

          // Model indiriliyor indikatörü
          if (!_hasPlacedObject && _isPlaneDetected)
            Center(child: _buildReadyOverlay(context)),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Geri butonu
          _glassButton(
            onTap: () => Navigator.of(context).pop(),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          // Başlık
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(120),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withAlpha(30), width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.accent,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'AR Aktif — ${arObjects[_selectedObjectIndex].name}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Temizle butonu
          _glassButton(
            onTap: _hasPlacedObject ? _clearAll : null,
            child: Icon(
              Icons.delete_outline_rounded,
              color: _hasPlacedObject ? Colors.redAccent : Colors.white38,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHintOverlay(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(160),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withAlpha(80)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.touch_app_rounded,
            color: AppTheme.primary.withAlpha(220),
            size: 40,
          ),
          const SizedBox(height: 8),
          const Text(
            'Telefonu yatay bir yüzeye\ndoğrult ve ekrana dokun',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '(Masa, zemin veya kitap üstü)',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withAlpha(130), fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildReadyOverlay(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.accent.withAlpha(40),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppTheme.accent.withAlpha(150)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: AppTheme.accent,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Yüzey tespit edildi — Dokunun!',
                style: TextStyle(
                  color: AppTheme.accent.withAlpha(230),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomPanel(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Colors.black.withAlpha(220), Colors.transparent],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 10),
                child: Text(
                  '3D Model Seç',
                  style: TextStyle(
                    color: Colors.white.withAlpha(180),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              SizedBox(
                height: 90,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: arObjects.length,
                  itemBuilder: (_, i) => _buildObjectTile(i),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildObjectTile(int index) {
    final obj = arObjects[index];
    final isSelected = _selectedObjectIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedObjectIndex = index;
          // Seçim değişince mevcut nesneyi temizle
          if (_hasPlacedObject) _clearAll();
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 10),
        width: 80,
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primary.withAlpha(40)
              : Colors.white.withAlpha(15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppTheme.primary : Colors.white.withAlpha(30),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(obj.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 4),
            Text(
              obj.name,
              style: TextStyle(
                color: isSelected ? AppTheme.primary : Colors.white70,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _glassButton({required Widget child, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(120),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withAlpha(40)),
        ),
        child: Center(child: child),
      ),
    );
  }
}
