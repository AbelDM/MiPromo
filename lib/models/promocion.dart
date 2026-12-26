class Promocion {
  final String id;
  final String colegioId;
  final int? anioInicio;
  final int anioEgreso;
  final String nombrePromo;
  final String? himnoOCancion;
  final String? fotoPortadaUrl;
  final String? logoUrl;

  const Promocion({
    required this.id,
    required this.colegioId,
    this.anioInicio,
    required this.anioEgreso,
    required this.nombrePromo,
    this.himnoOCancion,
    this.fotoPortadaUrl,
    this.logoUrl,
  });

  /// Rango promocional legible, ej. "2003 - 2007" o "2006"
  String get rangoAnios {
    if (anioInicio != null && anioInicio! < anioEgreso) {
      return '$anioInicio - $anioEgreso';
    }
    return '${anioEgreso - 4} - $anioEgreso';
  }

  Promocion copyWith({
    int? anioInicio,
    String? nombrePromo,
    String? himnoOCancion,
    String? fotoPortadaUrl,
    String? logoUrl,
  }) {
    return Promocion(
      id: id,
      colegioId: colegioId,
      anioInicio: anioInicio ?? this.anioInicio,
      anioEgreso: anioEgreso,
      nombrePromo: nombrePromo ?? this.nombrePromo,
      himnoOCancion: himnoOCancion ?? this.himnoOCancion,
      fotoPortadaUrl: fotoPortadaUrl ?? this.fotoPortadaUrl,
      logoUrl: logoUrl ?? this.logoUrl,
    );
  }

  factory Promocion.fromJson(Map<String, dynamic> json) => Promocion(
        id: json['id'] as String,
        colegioId: json['colegio_id'] as String,
        anioInicio: json['anio_inicio'] as int?,
        anioEgreso: json['anio_egreso'] as int,
        nombrePromo: json['nombre_promo'] as String? ?? '',
        himnoOCancion: json['himno_o_cancion'] as String?,
        fotoPortadaUrl: json['foto_portada_url'] as String?,
        logoUrl: json['logo_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'colegio_id': colegioId,
        'anio_inicio': anioInicio,
        'anio_egreso': anioEgreso,
        'nombre_promo': nombrePromo,
        'himno_o_cancion': himnoOCancion,
        'foto_portada_url': fotoPortadaUrl,
        'logo_url': logoUrl,
      };
}
