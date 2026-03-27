import 'dart:io';
import 'package:image/image.dart' as img;

List<List<List<List<double>>>> preprocessImage(File file) {
  img.Image? image = img.decodeImage(file.readAsBytesSync());

  img.Image resized = img.copyResize(image!, width: 224, height: 224);

  var input = List.generate(
    1,
        (_) => List.generate(
      224,
          (_) => List.generate(
        224,
            (_) => List.filled(3, 0.0),
      ),
    ),
  );

  for (int y = 0; y < 224; y++) {
    for (int x = 0; x < 224; x++) {
      var pixel = resized.getPixel(x, y);

      input[0][y][x][0] = (pixel.r / 127.5) - 1;
      input[0][y][x][1] = (pixel.g / 127.5) - 1;
      input[0][y][x][2] = (pixel.b / 127.5) - 1;
    }
  }

  // ✅ RETURN AFTER LOOP (IMPORTANT)
  return input;
}