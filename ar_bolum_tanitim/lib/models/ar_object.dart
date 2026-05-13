import 'package:vector_math/vector_math_64.dart';

class ArObject {
  final String name;
  final String emoji;
  final String description;
  final String modelUrl;
  final Vector3 scale;
  final Vector3 position;

  const ArObject({
    required this.name,
    required this.emoji,
    required this.description,
    required this.modelUrl,
    required this.scale,
    required this.position,
  });
}

/// Fuar'da gösterilecek 3D modeller
/// Kaynak: KhronosGroup açık lisanslı GLB örnekleri + Google model-viewer
final List<ArObject> arObjects = [
  ArObject(
    name: 'Robot',
    emoji: '🤖',
    description: 'Yapay Zeka & Robotik\nGeleceğin teknolojisi burada!',
    modelUrl:
        'https://raw.githubusercontent.com/mrdoob/three.js/dev/examples/models/gltf/RobotExpressive/RobotExpressive.glb',
    scale: Vector3(0.3, 0.3, 0.3),
    position: Vector3(0.0, 0.0, -0.5),
  ),
  ArObject(
    name: 'Ördek',
    emoji: '🦆',
    description: 'Flutter & 3D Grafik\nBu ördek AR\'ın gücünü gösteriyor!',
    modelUrl:
        'https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/main/2.0/Duck/glTF-Binary/Duck.glb',
    scale: Vector3(0.15, 0.15, 0.15),
    position: Vector3(0.0, 0.0, -0.5),
  ),
  ArObject(
    name: 'Kask',
    emoji: '⛑️',
    description: 'Endüstriyel Tasarım\nAR ile iş güvenliği simülasyonu',
    modelUrl:
        'https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/main/2.0/DamagedHelmet/glTF-Binary/DamagedHelmet.glb',
    scale: Vector3(0.25, 0.25, 0.25),
    position: Vector3(0.0, 0.0, -0.5),
  ),
  ArObject(
    name: 'Astronot',
    emoji: '🧑‍🚀',
    description: 'Bilgisayar Mühendisliği\nSınırları zorlayan teknoloji!',
    modelUrl:
        'https://raw.githubusercontent.com/mrdoob/three.js/dev/examples/models/gltf/Astronaut/Astronaut.glb',
    scale: Vector3(0.4, 0.4, 0.4),
    position: Vector3(0.0, 0.0, -0.5),
  ),
];
