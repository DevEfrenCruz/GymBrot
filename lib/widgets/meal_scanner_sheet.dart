import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';
import '../services/api_service_gymbrot.dart';
import '../theme/app_theme.dart';

class MealScannerSheet extends StatefulWidget {
  const MealScannerSheet({super.key});

  @override
  State<MealScannerSheet> createState() => _MealScannerSheetState();
}

class _MealScannerSheetState extends State<MealScannerSheet> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _imageBytes;
  Map<String, dynamic>? _analysis;
  double _portionMultiplier = 1.0;
  bool _isAnalyzing = false;
  bool _isSaving = false;
  String? _error;

  void _showPaywallModal(String detail) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.workspace_premium, color: Colors.amber),
            SizedBox(width: 8),
            Text('Pásate a GymBrot Pro'),
          ],
        ),
        content: Text(
          '$detail\n\nCon GymBrot Pro obtienes:\n'
          '• Escaneos nutricionales IA ilimitados al día.\n'
          '• +45 XP por cada comida registrada (50% extra).\n'
          '• Historial completo y análisis avanzado de macros.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Ahora no'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pasarela de suscripción Pro próximamente'),
                ),
              );
            },
            child: const Text('Ver planes Pro'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndAnalyze(ImageSource source) async {
    if (_isAnalyzing) return;

    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();

      setState(() {
        _imageBytes = bytes;
        _analysis = null;
        _portionMultiplier = 1.0;
        _error = null;
        _isAnalyzing = true;
      });

      final result = await ApiServiceGymbrot.analyzeMealImage(File(file.path));

      if (!mounted) return;
      setState(() {
        _analysis = result;
        _isAnalyzing = false;
      });
    } on QuotaExceededException catch (q) {
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _error = q.message;
      });
      _showPaywallModal(q.message);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isAnalyzing = false;
      });
    }
  }

  Future<void> _confirmMeal() async {
    if (_analysis == null || _isSaving) return;

    setState(() => _isSaving = true);

    try {
      final dishName = (_analysis!['dish_name'] as String?) ?? 'Comida';
      final baseCalories =
          (_analysis!['estimated_calories'] as num?)?.toInt() ?? 0;
      final proteinG = (_analysis!['protein_g'] as num?)?.toDouble() ?? 0.0;
      final carbsG = (_analysis!['carbs_g'] as num?)?.toDouble() ?? 0.0;
      final fatG = (_analysis!['fat_g'] as num?)?.toDouble() ?? 0.0;
      final coachTip = _analysis!['coach_tip'] as String?;

      final confirmRes = await ApiServiceGymbrot.confirmMeal(
        dishName: dishName,
        baseCalories: baseCalories,
        portionMultiplier: _portionMultiplier,
        proteinG: proteinG,
        carbsG: carbsG,
        fatG: fatG,
        coachTip: coachTip,
      );

      if (!mounted) return;
      await context.read<AuthProvider>().refreshUser();
      if (!mounted) return;
      await context.read<ProgressProvider>().syncFromBackend();

      final xpEarned = confirmRes['xp_earned'] ?? 30;
      final finalCal =
          confirmRes['meal']?['calories'] ?? (baseCalories * _portionMultiplier).round();

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '¡+$finalCal kcal registradas y +$xpEarned XP ganados!',
          ),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseCal = (_analysis?['estimated_calories'] as num?)?.toInt() ?? 0;
    final adjustedCal = (baseCal * _portionMultiplier).round();
    final protein =
        ((_analysis?['protein_g'] as num?)?.toDouble() ?? 0.0) * _portionMultiplier;
    final carbs =
        ((_analysis?['carbs_g'] as num?)?.toDouble() ?? 0.0) * _portionMultiplier;
    final fat =
        ((_analysis?['fat_g'] as num?)?.toDouble() ?? 0.0) * _portionMultiplier;

    final scansUsed = _analysis?['scans_used_today'];
    final scansLimit = _analysis?['scans_limit'];

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Escáner Nutricional IA',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isAnalyzing
                        ? null
                        : () => _pickAndAnalyze(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Cámara'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isAnalyzing
                        ? null
                        : () => _pickAndAnalyze(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galería'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_imageBytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  _imageBytes!,
                  height: 180,
                  fit: BoxFit.cover,
                ),
              ),
            if (_isAnalyzing) ...[
              const SizedBox(height: 20),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 8),
              const Text(
                'Analizando ingredientes y macros en el servidor...',
                textAlign: TextAlign.center,
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ],
            if (_analysis != null) ...[
              const SizedBox(height: 16),
              if (scansUsed != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    scansLimit != null
                        ? 'Escaneos hoy: $scansUsed de $scansLimit (Plan Free)'
                        : 'Escaneos hoy: $scansUsed (Plan Pro ilimitado)',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.right,
                  ),
                ),
              Card(
                color: Colors.grey.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (_analysis!['dish_name'] as String?) ?? 'Plato detectado',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$adjustedCal kcal estimadas',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Proteína: ${protein.toStringAsFixed(1)}g  •  '
                        'Carbs: ${carbs.toStringAsFixed(1)}g  •  '
                        'Grasas: ${fat.toStringAsFixed(1)}g',
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Tamaño de porción:',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: [0.5, 1.0, 1.5, 2.0].map((mult) {
                          return ChoiceChip(
                            label: Text('${mult}x'),
                            selected: _portionMultiplier == mult,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() => _portionMultiplier = mult);
                              }
                            },
                          );
                        }).toList(),
                      ),
                      if (_analysis!['coach_tip'] != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          '💡 ${_analysis!['coach_tip']}',
                          style: const TextStyle(
                            fontStyle: FontStyle.italic,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _confirmMeal,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.check),
                label: Text(_isSaving
                    ? 'Guardando...'
                    : 'Registrar comida (+30 XP)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}