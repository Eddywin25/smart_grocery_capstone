import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:smart_grocery/services/recognition/edge_ml_service.dart';

void main() {
  group('preprocessImageForModel', () {
    final jpeg = img.encodeJpg(
      img.Image(width: 40, height: 30)..clear(img.ColorRgb8(255, 255, 255)),
    );

    test('resizes to [1, 224, 224, 3] and normalizes RGB to [-1, 1]', () async {
      final tensor = await preprocessImageForModel(jpeg, 224);

      expect(tensor.length, 1);
      expect(tensor[0].length, 224);
      expect(tensor[0][0].length, 224);
      expect(tensor[0][0][0].length, 3);
      expect(tensor[0][112][112][0], closeTo(1.0, 0.02));
      expect(tensor[0][112][112][1], closeTo(1.0, 0.02));
      expect(tensor[0][112][112][2], closeTo(1.0, 0.02));
    });

    test('undecodable bytes surface as an error', () async {
      await expectLater(
        preprocessImageForModel(Uint8List.fromList([1, 2, 3]), 224),
        throwsA(anything),
      );
    });
  });
}
