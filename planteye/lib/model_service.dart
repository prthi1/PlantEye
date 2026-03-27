import 'package:tflite_flutter/tflite_flutter.dart';

class ModelService {
  late Interpreter interpreter;

  Future<void> loadModel() async {
    print("⏳ Loading model...");

    interpreter = await Interpreter.fromAsset('assets/model.tflite');

    print("✅ Model Loaded Successfully");
  }
}