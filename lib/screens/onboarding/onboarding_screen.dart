import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../services/app_state.dart';
import '../../services/mock_data.dart';

/// Flujo guiado obligatorio:
/// Colegio -> Año de egreso -> Nombre de la Promoción -> Sección (ej. 5to "A")
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;

  final _colegioCtrl = TextEditingController(
    text: MockData.colegios.first.nombre,
  );
  final _ciudadCtrl = TextEditingController(
    text: MockData.colegios.first.ciudad,
  );
  final _anioCtrl = TextEditingController(text: '2006');
  final _promoCtrl = TextEditingController(text: 'Bodas de Porcelana 2006');
  final _seccionCtrl = TextEditingController(text: '5to "A"');

  @override
  void dispose() {
    _colegioCtrl.dispose();
    _ciudadCtrl.dispose();
    _anioCtrl.dispose();
    _promoCtrl.dispose();
    _seccionCtrl.dispose();
    super.dispose();
  }

  void _siguiente() {
    if (_step < 3) {
      setState(() => _step += 1);
      return;
    }

    final anio = int.tryParse(_anioCtrl.text.trim()) ?? DateTime.now().year;
    final esDelegadoNuevo = context.read<AppState>().completeOnboarding(
          nombreColegio: _colegioCtrl.text,
          ciudadColegio: _ciudadCtrl.text,
          anioEgreso: anio,
          nombrePromo: _promoCtrl.text,
          nombreSeccion: _seccionCtrl.text,
        );

    final msg = esDelegadoNuevo
        ? '¡Creaste tu sección! Ahora eres el primer Delegado.'
        : 'Solicitud enviada. Tu Delegado confirmará tu ingreso pronto.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final titulos = [
      '1. ¿Cuál es tu Colegio?',
      '2. Año de egreso',
      '3. Nombre de tu Promoción',
      '4. Tu Sección',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Encuentra tu Promoción'),
        actions: [
          TextButton(
            onPressed: () => context.read<AppState>().logout(),
            child: const Text(
              'Salir',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Indicador de progreso jerárquico
              Row(
                children: List.generate(4, (index) {
                  final activo = index <= _step;
                  return Expanded(
                    child: Container(
                      height: 6,
                      margin: EdgeInsets.only(right: index < 3 ? 6 : 0),
                      decoration: BoxDecoration(
                        color: activo ? AppColors.secondary : AppColors.divider,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 10),
              Text(
                'Colegio  ›  Año  ›  Promoción  ›  Sección',
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(titulos[_step], style: textTheme.headlineMedium),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: _buildStepContent(context),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (_step > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _step -= 1),
                        child: const Text('Atrás'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _siguiente,
                      child: Text(
                        _step < 3 ? 'Siguiente' : 'Unirme o crear sección',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _colegioCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre del colegio',
                prefixIcon: Icon(Icons.school_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ciudadCtrl,
              decoration: const InputDecoration(
                labelText: 'Ciudad',
                hintText: 'Ej. Lima, Perú',
                prefixIcon: Icon(Icons.location_city_outlined),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Colegios sugeridos:',
              style: textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: MockData.colegios.map((col) {
                return ActionChip(
                  label: Text(col.nombre),
                  onPressed: () {
                    setState(() {
                      _colegioCtrl.text = col.nombre;
                      _ciudadCtrl.text = col.ciudad;
                    });
                  },
                );
              }).toList(),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _anioCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Año en que terminaste el colegio',
                hintText: 'Ej. 2006',
                prefixIcon: Icon(Icons.calendar_today_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Usamos el año de egreso para agrupar a todas las secciones de tu promoción.',
              style: textTheme.bodySmall,
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _promoCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre oficial o apodo de la promoción',
                hintText: 'Ej. Bodas de Porcelana 2006',
                prefixIcon: Icon(Icons.workspace_premium_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Aparecerá en la portada de tu Anuario Vivo junto al nombre de tu colegio.',
              style: textTheme.bodySmall,
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _seccionCtrl,
              decoration: const InputDecoration(
                labelText: 'Sección (ej. 5to "A", 5to "B", 5to "C")',
                prefixIcon: Icon(Icons.groups_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: ['5to "A"', '5to "B"', '5to "C"'].map((sec) {
                return ChoiceChip(
                  label: Text(sec),
                  selected: _seccionCtrl.text.trim() == sec,
                  onSelected: (_) => setState(() => _seccionCtrl.text = sec),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Si la sección ya existe (como 5to "A" o 5to "B" de 2006), tu solicitud quedará pendiente hasta que el Delegado te apruebe. Si creas una sección nueva (ej. 5to "C"), te conviertes automáticamente en su primer Delegado.',
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
    }
  }
}
