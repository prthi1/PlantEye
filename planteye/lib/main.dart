import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'model_service.dart';
import 'image_utils.dart';
import 'predictor.dart';
import 'disease_info.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlantEye',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final picker = ImagePicker();
  final modelService = ModelService();

  File? image;
  List<String> labels = [];

  String result = "";
  String confidence = "";
  String description = "";
  String treatment = "";
  bool isModelLoaded = false;

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    await modelService.loadModel();
    labels = await loadLabels();

    setState(() {
      isModelLoaded = true;
    });
  }


  Future pickImage(ImageSource source) async {
    final picked = await picker.pickImage(source: source);

    if (picked != null) {
      setState(() {
        image = File(picked.path);

        // Reset old results
        result = "";
        confidence = "";
        description = "";
        treatment = "";
      });
    }
  }

  void runPrediction() {
    if (image == null || !isModelLoaded) return;

    var input = preprocessImage(image!);
    var output = predict(modelService.interpreter, input, labels);

    setState(() {
      result = output["label"];
      confidence = output["confidence"];

      description = diseaseInfo[result]?["description"] ?? "No info";
      treatment = diseaseInfo[result]?["treatment"] ?? "No info";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("🌿 PlantEye AI")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            image != null
                ? Image.file(image!, height: 200)
                : Text("No image selected"),

            SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => pickImage(ImageSource.gallery),
                  icon: Icon(Icons.image),
                  label: Text("Gallery"),
                ),
                ElevatedButton.icon(
                  onPressed: () => pickImage(ImageSource.camera),
                  icon: Icon(Icons.camera_alt),
                  label: Text("Camera"),
                ),
              ],
            ),

            SizedBox(height: 20),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: (image != null && isModelLoaded) ? runPrediction : null,
              child: Text(isModelLoaded ? "🔍 Predict" : "Loading Model..."),
            ),

            if (result.isNotEmpty) ...[
              Text("Disease: $result", style: TextStyle(fontSize: 18)),
              Text("Confidence: $confidence %"),

              SizedBox(height: 10),

              Text("Description: $description"),
              Text("Treatment: $treatment"),
            ]
          ],
        ),
      ),
    );
  }
}