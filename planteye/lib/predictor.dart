import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

Future<List<String>> loadLabels() async {
  final data = await rootBundle.loadString('assets/labels.txt');
  return data.split('\n');
}

Map<String, dynamic> predict(
    Interpreter interpreter, var input, List<String> labels) {

  var output = List.generate(1, (_) => List.filled(labels.length, 0.0));

  interpreter.run(input, output);

  double maxVal = output[0][0];
  int index = 0;

  for (int i = 1; i < output[0].length; i++) {
    if (output[0][i] > maxVal) {
      maxVal = output[0][i];
      index = i;
    }
  }

  return {
    "label": labels[index],
    "confidence": (maxVal * 100).toStringAsFixed(2)
  };
}