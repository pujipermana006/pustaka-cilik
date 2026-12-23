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
  const MapBuildingArt({super.key, required this.kind, this.size = 104});

  final MapBuildingKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Decode at or above the physical display size, keeping the native aspect
    // ratio. Bucket sizes to share cached artwork between the banner and cards.
    final pixels =
        (size * MediaQuery.devicePixelRatioOf(context) * 1.12 / 64).ceil() * 64;
    final image = AssetImage('assets/images/story/${kind.name}.webp');
    return Image(
      image: pixels >= 308
          ? image
          : ResizeImage(
              image,
              width: pixels,
              height: pixels,
              policy: ResizeImagePolicy.fit,
            ),
      width: size * 1.12,
      height: size,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    );
  }
}
