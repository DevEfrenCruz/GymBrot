import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service_gymbrot.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        children: [
          Container(
            color: Colors.blue,
            child: const Center(
              child: Text(
                'Bienvenido a GymBrot',
                style: TextStyle(fontSize: 24, color: Colors.white),
              ),
            ),
          ),
          Container(
            color: Colors.green,
            child: const Center(
              child: Text(
                'Escanea tus comidas con IA',
                style: TextStyle(fontSize: 24, color: Colors.white),
              ),
            ),
          ),
          Container(
            color: Colors.orange,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '¡Comienza ahora!',
                  style: TextStyle(fontSize: 24, color: Colors.white),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  child: const Text('Empezar'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingFormScreen extends StatefulWidget {
  final String email;
  const OnboardingFormScreen({super.key, this.email = ''});

  @override
  State<OnboardingFormScreen> createState() => _OnboardingFormScreenState();
}

class _OnboardingFormScreenState extends State<OnboardingFormScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _gender;
  String? _goal;
  String _activityLevel = 'moderate';
  DateTime? _dateOfBirth;
  double? _weight;
  double? _height;
  bool _loading = false;
  String? _error;

  final Map<String, String> _genderMap = {
    'Masculino': 'M',
    'Femenino': 'F',
  };

  final Map<String, String> _goalMap = {
    'Perder grasa': 'lose_fat',
    'Mantener peso': 'maintain',
    'Ganar masa muscular': 'gain_muscle',
  };

  final Map<String, String> _activityMap = {
    'Sedentario (poco o nada de ejercicio)': 'sedentary',
    'Ligero (1-3 días/semana)': 'light',
    'Moderado (3-5 días/semana)': 'moderate',
    'Activo (6-7 días/semana)': 'active',
  };

  int _calculateAge(DateTime birthDate) {
    final today = DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dateOfBirth == null) {
      setState(() => _error = 'Selecciona tu fecha de nacimiento');
      return;
    }

    _formKey.currentState!.save();
    final age = _calculateAge(_dateOfBirth!);
    if (age < 13 || age > 100) {
      setState(() => _error = 'Debes tener entre 13 y 100 años');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await ApiServiceGymbrot.saveBiometrics(
        weightKg: _weight!,
        heightCm: _height!,
        age: age,
        gender: _gender!,
        goal: _goal!,
        activityLevel: _activityLevel,
      );

      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      auth.markOnboardingComplete();
      await auth.refreshUser();

      final bmi = res['bmi'];
      final targetCal = res['target_calories_in'];

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Perfil listo • IMC: $bmi • Meta diaria: $targetCal kcal',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Completa tu perfil biométrico')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Calcularemos tu IMC y meta calórica personalizada',
                style: TextStyle(fontSize: 15, color: Color(0xFF555555)),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime(1998, 1, 1),
                    firstDate: DateTime(1930),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setState(() => _dateOfBirth = picked);
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha de nacimiento',
                    prefixIcon: Icon(Icons.cake),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _dateOfBirth == null
                        ? 'Selecciona tu fecha de nacimiento'
                        : '${_dateOfBirth!.toLocal()}'.split(' ')[0],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Sexo biológico (para cálculo metabólico)',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                items: _genderMap.entries
                    .map((e) =>
                        DropdownMenuItem(value: e.value, child: Text(e.key)))
                    .toList(),
                onChanged: (v) => setState(() => _gender = v),
                validator: (v) => v == null ? 'Selecciona una opción' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Peso actual (kg)',
                  prefixIcon: Icon(Icons.monitor_weight_outlined),
                  border: OutlineInputBorder(),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onSaved: (v) => _weight = double.tryParse(v ?? ''),
                validator: (v) {
                  final val = double.tryParse(v ?? '');
                  if (val == null || val < 30 || val > 300) {
                    return 'Ingresa un peso válido (30 - 300 kg)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Altura (cm)',
                  prefixIcon: Icon(Icons.height),
                  border: OutlineInputBorder(),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onSaved: (v) => _height = double.tryParse(v ?? ''),
                validator: (v) {
                  final val = double.tryParse(v ?? '');
                  if (val == null || val < 100 || val > 250) {
                    return 'Ingresa una altura válida (100 - 250 cm)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Objetivo principal',
                  prefixIcon: Icon(Icons.flag_outlined),
                  border: OutlineInputBorder(),
                ),
                items: _goalMap.entries
                    .map((e) =>
                        DropdownMenuItem(value: e.value, child: Text(e.key)))
                    .toList(),
                onChanged: (v) => setState(() => _goal = v),
                validator: (v) => v == null ? 'Selecciona un objetivo' : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _activityLevel,
                decoration: const InputDecoration(
                  labelText: 'Nivel de actividad física',
                  prefixIcon: Icon(Icons.directions_run),
                  border: OutlineInputBorder(),
                ),
                items: _activityMap.entries
                    .map((e) =>
                        DropdownMenuItem(value: e.value, child: Text(e.key)))
                    .toList(),
                onChanged: (v) =>
                    setState(() => _activityLevel = v ?? 'moderate'),
              ),
              const SizedBox(height: 22),
              if (_error != null) ...[
                Text(
                  _error!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
              ],
              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Guardar y calcular metas',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}