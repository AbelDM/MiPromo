import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';

/// Flujo guiado obligatorio conectado a Supabase:
/// Colegio -> Año de egreso -> Nombre de la Promoción -> Sección (ej. 5to "A")
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;

  final _colegioCtrl = TextEditingController();
  final _ciudadCtrl = TextEditingController(text: 'Lima, Perú');
  final _anioCtrl = TextEditingController();
  final _promoCtrl = TextEditingController();
  final _seccionCtrl = TextEditingController(text: '5to "A"');

  List<Colegio> _colegiosEncontrados = [];
  bool _buscandoColegios = false;

  @override
  void initState() {
    super.initState();
    _cargarColegios('');
  }

  @override
  void dispose() {
    _colegioCtrl.dispose();
    _ciudadCtrl.dispose();
    _anioCtrl.dispose();
    _promoCtrl.dispose();
    _seccionCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarColegios(String query) async {
    setState(() => _buscandoColegios = true);
    final res = await context.read<AppState>().buscarColegios(query);
    if (!mounted) return;
    setState(() {
      _colegiosEncontrados = res;
      _buscandoColegios = false;
    });
  }

  Future<void> _siguiente() async {
    if (_step == 0 && _colegioCtrl.text.trim().length < 3) {
      _showMsg('Ingresa el nombre de tu colegio.');
      return;
    }
    if (_step == 1) {
      final anio = int.tryParse(_anioCtrl.text.trim());
      if (anio == null || anio < 1940 || anio > 2100) {
        _showMsg('Ingresa un año de egreso válido (ej. 2006).');
        return;
      }
    }
    if (_step == 2 && _promoCtrl.text.trim().isEmpty) {
      _promoCtrl.text = 'Promoción ${_anioCtrl.text.trim()}';
    }
    if (_step < 3) {
      setState(() => _step += 1);
      return;
    }

    if (_seccionCtrl.text.trim().isEmpty) {
      _showMsg('Ingresa tu sección (ej. 5to "A").');
      return;
    }

    final anio = int.tryParse(_anioCtrl.text.trim()) ?? DateTime.now().year;
    final state = context.read<AppState>();
    final esDelegadoNuevo = await state.completeOnboarding(
      nombreColegio: _colegioCtrl.text,
      ciudadColegio: _ciudadCtrl.text,
      anioEgreso: anio,
      nombrePromo: _promoCtrl.text,
      nombreSeccion: _seccionCtrl.text,
    );

    if (!mounted) return;
    if (esDelegadoNuevo == null) {
      _showMsg(state.errorMessage ?? 'Ocurrió un error al registrar tu sección.');
      return;
    }

    final msg = esDelegadoNuevo
        ? '¡Creaste tu sección! Ahora eres el primer Delegado.'
        : 'Solicitud enviada. Tu Delegado confirmará tu ingreso pronto.';
    _showMsg(msg);
  }

  void _showMsg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isBusy = context.select<AppState, bool>((s) => s.isBusy);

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
            onPressed: isBusy ? null : () => context.read<AppState>().logout(),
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
                        onPressed:
                            isBusy ? null : () => setState(() => _step -= 1),
                        child: const Text('Atrás'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: isBusy ? null : _siguiente,
                      child: isBusy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _step < 3
                                  ? 'Siguiente'
                                  : 'Unirme o crear sección',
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
              onChanged: _cargarColegios,
              decoration: const InputDecoration(
                labelText: 'Busca o escribe el nombre de tu colegio',
                hintText: 'Ej. I.E. Emblemática Ricardo Palma',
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
            if (_buscandoColegios)
              const LinearProgressIndicator()
            else if (_colegiosEncontrados.isNotEmpty) ...[
              Text(
                'Colegios registrados en MiPromo:',
                style: textTheme.labelMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _colegiosEncontrados.map((col) {
                  return ActionChip(
                    label: Text('${col.nombre} (${col.ciudad})'),
                    onPressed: () {
                      setState(() {
                        _colegioCtrl.text = col.nombre;
                        _ciudadCtrl.text = col.ciudad;
                      });
                    },
                  );
                }).toList(),
              ),
            ] else
              Text(
                'Si tu colegio aún no aparece, escríbelo arriba y lo crearemos automáticamente.',
                style: textTheme.bodySmall,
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
              'Usamos el año de egreso para agrupar todas las secciones de tu promoción.',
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
              'Si la promoción de ese año ya existe en tu colegio, nos uniremos a ella automáticamente.',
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
              children: ['5to "A"', '5to "B"', '5to "C"', '5to "D"'].map((sec) {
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
                      'Si la sección ya existe, tu solicitud quedará pendiente hasta que el Delegado te apruebe. Si eres el primero en crearla, te conviertes automáticamente en Delegado aprobado.',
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
