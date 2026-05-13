class ModelItem {
  final String name;
  final String emoji;
  final String description;
  final String category;
  final String glbUrl;
  final String? usdzUrl; // iOS AR Quick Look için
  final String colorHex;

  const ModelItem({
    required this.name,
    required this.emoji,
    required this.description,
    required this.category,
    required this.glbUrl,
    this.usdzUrl,
    required this.colorHex,
  });
}

const List<ModelItem> arModels = [
  ModelItem(
    name: 'Astronot',
    emoji: '🧑‍🚀',
    description:
        'Bilgisayar Mühendisliği bölümümüz, sizi sınırları zorlayan teknolojilere hazırlar.',
    category: 'Yazılım & AI',
    glbUrl: 'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
    usdzUrl: 'https://modelviewer.dev/shared-assets/models/Astronaut.usdz',
    colorHex: '00D2FF',
  ),
  ModelItem(
    name: 'Robot',
    emoji: '🤖',
    description:
        'Robotik ve otomasyon alanında geleceğin mühendisleri burada yetişiyor.',
    category: 'Robotik & AI',
    glbUrl:
        'https://raw.githubusercontent.com/mrdoob/three.js/dev/examples/models/gltf/RobotExpressive/RobotExpressive.glb',
    colorHex: '7B2FBE',
  ),
  ModelItem(
    name: 'Miğfer',
    emoji: '⛑️',
    description:
        'Artırılmış gerçeklik ile iş güvenliği ve endüstriyel tasarım simülasyonları.',
    category: 'Endüstri & Tasarım',
    glbUrl:
        'https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/main/2.0/DamagedHelmet/glTF-Binary/DamagedHelmet.glb',
    colorHex: 'FF6B35',
  ),
  ModelItem(
    name: 'Flutter Ördek',
    emoji: '🦆',
    description:
        'Bölümümüzde Flutter ile mobil ve web uygulamaları geliştirmeyi öğreniyorsunuz.',
    category: 'Mobil Geliştirme',
    glbUrl:
        'https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/main/2.0/Duck/glTF-Binary/Duck.glb',
    colorHex: 'FFB800',
  ),
];
