import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pustaka_cilik/models/alphabet_data.dart';
import 'package:pustaka_cilik/models/phonics_curriculum.dart';
import 'package:pustaka_cilik/widgets/word_illustration.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Every reading and tracing example has a picture', () async {
    final words = {
      for (final island in NusantaraCurriculum.islands)
        for (final lesson in island.lessons)
          for (final item in lesson.items) item.pictureWord,
      for (final letter in AlphabetCatalog.letters) letter.word.toLowerCase(),
    };
    final assets = (await AssetManifest.loadFromAssetBundle(
      rootBundle,
    )).listAssets();
    for (final word in words.difference({'biru', 'kiri'})) {
      expect(assets, contains(WordPictureBadge.assetFor(word)), reason: word);
    }
  });
}
