import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dailynutryapp/services/analysis_service.dart';
import 'package:dailynutryapp/utils/pengubah_nutrisi.dart';
import '../widgets/ingredient_accordion.dart';
import '../widgets/input_nutrisi.dart';

class HasilUploadPage extends StatefulWidget {
  final String imagePath;
  const HasilUploadPage({super.key, required this.imagePath});

  @override
  State<HasilUploadPage> createState() => _HasilUploadPageState();
}

class _HasilUploadPageState extends State<HasilUploadPage> {
  bool isLoading = true;
  List<dynamic> classifiedResults = [];
  int? uploadId;

  final gulaController = TextEditingController();
  final garamController = TextEditingController();
  final lemakController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _uploadImage();
  }

  Future<void> _uploadImage() async {
    try {
      final data = await AnalysisService.uploadImage(widget.imagePath);
      setState(() {
        classifiedResults = data["results"] ?? [];
        uploadId = data["upload_id"];
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      _snack("Gagal upload OCR: $e", false);
    }
  }

  Future<void> _saveAnalysis() async {
    if (uploadId == null) return;

    try {
      await AnalysisService.saveAnalysis(
        uploadId: uploadId!,
        sugar: double.tryParse(gulaController.text) ?? 0,
        saltGram: mgToGram(double.tryParse(garamController.text) ?? 0),
        fat: double.tryParse(lemakController.text) ?? 0,
      );
      _snack("Analisis berhasil disimpan", true);
      Navigator.pop(context);
    } catch (e) {
      _snack("Gagal simpan: $e", false);
    }
  }

  void _snack(String msg, bool success) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: success ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    gulaController.dispose();
    garamController.dispose();
    lemakController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? theme.colorScheme.background : Colors.grey.shade100,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _header(theme),
              _imagePreview(),
              _resultSection(isDark),
              _inputSection(theme, isDark),
              _saveButton(theme),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(ThemeData theme) => AppBar(
    backgroundColor: theme.colorScheme.primary,
    foregroundColor: Colors.white,
    title: const Text("Hasil Upload"),
    leading: BackButton(color: Colors.white),
  );

  Widget _imagePreview() => Padding(
    padding: const EdgeInsets.all(16),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.file(
        File(widget.imagePath),
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    ),
  );

  Widget _resultSection(bool isDark) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(),
      );
    }

    if (classifiedResults.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text("Tidak ada hasil"),
      );
    }

    return Column(
      children: classifiedResults
          .map((e) => IngredientAccordion(item: e))
          .toList(),
    );
  }

  Widget _inputSection(ThemeData theme, bool isDark) => Padding(
    padding: const EdgeInsets.all(16),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? theme.colorScheme.surface : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Input Nutrisi",
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          NutritionInput(label: "Gula (gram)", controller: gulaController),
          NutritionInput(label: "Garam (mg)", controller: garamController),
          NutritionInput(label: "Lemak (gram)", controller: lemakController),
        ],
      ),
    ),
  );

  Widget _saveButton(ThemeData theme) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: _saveAnalysis,
        icon: const Icon(Icons.save_rounded),
        label: const Text("Simpan Analisis"),
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    ),
  );
}