enum CategoriaRecuerdo { epocaEscolar, reencuentros }

class Recuerdo {
  final String id;
  final String promocionId;
  final String? seccionId;
  final String usuarioId;
  final String autorNombre;
  final String imagenUrl;
  final CategoriaRecuerdo categoria;
  final String descripcionCorta;
  final int anioFoto;
  final String? localFilePath;

  const Recuerdo({
    required this.id,
    required this.promocionId,
    this.seccionId,
    required this.usuarioId,
    required this.autorNombre,
    required this.imagenUrl,
    required this.categoria,
    required this.descripcionCorta,
    required this.anioFoto,
    this.localFilePath,
  });

  static CategoriaRecuerdo parseCategoria(String? raw) {
    return raw == 'reencuentros'
        ? CategoriaRecuerdo.reencuentros
        : CategoriaRecuerdo.epocaEscolar;
  }

  static String categoriaToDb(CategoriaRecuerdo categoria) {
    return categoria == CategoriaRecuerdo.reencuentros
        ? 'reencuentros'
        : 'epoca_escolar';
  }

  factory Recuerdo.fromJson(
    Map<String, dynamic> json, {
    String? autorNombreFallback,
  }) {
    final usuarioJoin = json['usuarios'] as Map<String, dynamic>?;
    final nombre = usuarioJoin?['nombre_completo'] as String? ??
        autorNombreFallback ??
        'Compañero de promo';

    return Recuerdo(
      id: json['id'] as String,
      promocionId: json['promocion_id'] as String,
      seccionId: json['seccion_id'] as String?,
      usuarioId: json['usuario_id'] as String,
      autorNombre: nombre,
      imagenUrl: json['imagen_url'] as String? ?? '',
      categoria: parseCategoria(json['categoria'] as String?),
      descripcionCorta: json['descripcion_corta'] as String? ?? '',
      anioFoto: json['anio_foto'] as int? ?? DateTime.now().year,
    );
  }
}
