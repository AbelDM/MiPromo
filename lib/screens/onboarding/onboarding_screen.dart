import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';

/// Flujo guiado obligatorio conectado a Supabase:
/// Colegio -> Año (inicio - egreso) -> Nombre de la Promoción -> Sección (sin límite)
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;

  final _colegioCtrl = TextEditingController();
  final _ciudadCtrl = TextEditingController(text: 'Lima, Perú');
  final _anioInicioCtrl = TextEditingController();
  final _anioEgresoCtrl = TextEditingController();
  final _promoCtrl = TextEditingController();
  final _seccionCtrl = TextEditingController(text: '5to "A"');

  Colegio? _colegioSeleccionado;
  List<Colegio> _colegiosEncontrados = [];
  bool _buscandoColegios = false;

  static const List<String> _seccionesSugeridas = [
    '5to "A"',
    '5to "B"',
    '5to "C"',
    '5to "D"',
    '5to "E"',
    '5to "F"',
    '5to "G"',
    '5to "H"',
    '5to "I"',
    '5to "J"',
    '5to "K"',
    '5to "L"',
    '5to "M"',
    '5to "N"',
    '5to "O"',
    '5to "P"',
  ];

  @override
  void initState() {
    super.initState();
    _cargarColegios('');
  }

  @override
  void dispose() {
    _colegioCtrl.dispose();
    _ciudadCtrl.dispose();
    _anioInicioCtrl.dispose();
    _anioEgresoCtrl.dispose();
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
      _showMsg('Selecciona o ingresa el nombre de tu colegio.');
      return;
    }
    if (_step == 1) {
      final anioEgreso = int.tryParse(_anioEgresoCtrl.text.trim());
      if (anioEgreso == null || anioEgreso < 1940 || anioEgreso > 2100) {
        _showMsg('Ingresa un año de egreso válido (ej. 2007).');
        return;
      }
      if (_anioInicioCtrl.text.trim().isEmpty) {
        _anioInicioCtrl.text = '${anioEgreso - 4}';
      }
    }
    if (_step == 2 && _promoCtrl.text.trim().isEmpty) {
      _promoCtrl.text = 'Promoción ${_anioEgresoCtrl.text.trim()}';
    }
    if (_step < 3) {
      setState(() => _step += 1);
      return;
    }

    if (_seccionCtrl.text.trim().isEmpty) {
      _showMsg('Ingresa tu sección (ej. 5to "A" o 5to "P").');
      return;
    }

    final anioEgreso =
        int.tryParse(_anioEgresoCtrl.text.trim()) ?? DateTime.now().year;
    final anioInicio = int.tryParse(_anioInicioCtrl.text.trim());

    final state = context.read<AppState>();
    final esDelegadoNuevo = await state.completeOnboarding(
      colegioSeleccionado: _colegioSeleccionado,
      nombreColegio: _colegioCtrl.text,
      ciudadColegio: _ciudadCtrl.text,
      anioInicio: anioInicio,
      anioEgreso: anioEgreso,
      nombrePromo: _promoCtrl.text,
      nombreSeccion: _seccionCtrl.text,
    );

    if (!mounted) return;
    if (esDelegadoNuevo == null) {
      _showMsg(
        state.errorMessage ?? 'Ocurrió un error al registrar tu sección.',
      );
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
      '2. Años de tu Promoción',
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
              onChanged: (q) {
                _colegioSeleccionado = null;
                _cargarColegios(q);
              },
              decoration: const InputDecoration(
                labelText: 'Busca tu colegio',
                hintText: 'Ej. I.E. Emblemática Ricardo Palma',
                prefixIcon: Icon(Icons.school_outlined),
              ),
            ),
            const SizedBox(height: 14),
            if (_buscandoColegios)
              const LinearProgressIndicator()
            else if (_colegiosEncontrados.isNotEmpty) ...[
              Text(
                'Colegios disponibles (${_colegiosEncontrados.length}):',
                style: textTheme.labelMedium,
              ),
              const SizedBox(height: 8),
              ..._colegiosEncontrados.map((col) {
                final selected = _colegioSeleccionado?.id == col.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    color: selected ? AppColors.secondarySoft : AppColors.surface,
                    child: ListTile(
                      leading: Icon(
                        col.verificado
                            ? Icons.verified_rounded
                            : Icons.school_outlined,
                        color: col.verificado
                            ? AppColors.secondary
                            : AppColors.primary,
                      ),
                      title: Text(col.nombre),
                      subtitle: Text(col.ciudad),
                      trailing: selected
                          ? const Icon(
                              Icons.check_circle,
                              color: AppColors.statusApproved,
                            )
                          : null,
                      onTap: () {
                        setState(() {
                          _colegioSeleccionado = col;
                          _colegioCtrl.text = col.nombre;
                          _ciudadCtrl.text = col.ciudad;
                        });
                      },
                    ),
                  ),
                );
              }),
            ] else
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Text(
                  'No encontramos ese colegio todavía. Los colegios nuevos son registrados por el Administrador de MiPromo para mantener el catálogo verificado.',
                  style: textTheme.bodySmall,
                ),
              ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _anioEgresoCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Año de egreso (fin de secundaria)',
                hintText: 'Ej. 2007',
                prefixIcon: Icon(Icons.calendar_today_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _anioInicioCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Año de inicio (opcional, ej. 2003)',
                hintText: 'Ej. 2003 (para mostrar 2003 - 2007)',
                prefixIcon: Icon(Icons.history_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'El rango promocional aparecerá debajo del logo de tu promoción en el directorio del colegio.',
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
                hintText: 'Ej. Bodas de Porcelana',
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
                labelText: 'Escribe cualquier sección (sin límite)',
                hintText: 'Ej. 5to "A", 5to "P", 5to "16"',
                prefixIcon: Icon(Icons.groups_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Sugerencias rápidas (puedes escribir cualquier otra):',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _seccionesSugeridas.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final sec = _seccionesSugeridas[index];
                  return ChoiceChip(
                    label: Text(sec),
                    selected: _seccionCtrl.text.trim() == sec,
                    onSelected: (_) => setState(() => _seccionCtrl.text = sec),
                  );
                },
              ),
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
                      'Si la sección ya existe, quedarás pendiente hasta que el Delegado te apruebe. Si eres el primero en crearla, te conviertes automáticamente en Delegado aprobado.',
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
