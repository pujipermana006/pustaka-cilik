import 'package:flutter/material.dart';

enum MapBuildingKind {
  soundTreehouse,
  syllableLighthouse,
  wordLibraryHut,
  alphabetStudio,
  hijaiyahDome,
  stemWorkshop,
  numberGarden,
  coloringStudio,
  memoryHouse,
  cookingKitchen,
  smartHome,
  codingLab,
}

class MapBuildingArt extends StatelessWidget {
  const MapBuildingArt({
    super.key,
    required this.kind,
    this.size = 104,
  });

  final MapBuildingKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/story/${kind.name}.webp',
      width: size * 1.12,
      height: size,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    );
  }
}
