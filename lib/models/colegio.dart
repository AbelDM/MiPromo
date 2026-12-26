class Colegio {
  final String id;
  final String nombre;
  final String ciudad;
  final String? logoUrl;
  final bool verificado;

  // Ficha detallada
  final String? descripcion;
  final String? direccion;
  final int? anioFundacion;
  final String? telefono;
  final String? correoContacto;

  // Redes sociales opcionales
  final String? facebookUrl;
  final String? instagramUrl;
  final String? tiktokUrl;
  final String? youtubeUrl;
  final String? webUrl;

  const Colegio({
    required this.id,
    required this.nombre,
    required this.ciudad,
    this.logoUrl,
    this.verificado = false,
    this.descripcion,
    this.direccion,
    this.anioFundacion,
    this.telefono,
    this.correoContacto,
    this.facebookUrl,
    this.instagramUrl,
    this.tiktokUrl,
    this.youtubeUrl,
    this.webUrl,
  });

  bool get tieneRedesSociales =>
      (facebookUrl?.isNotEmpty ?? false) ||
      (instagramUrl?.isNotEmpty ?? false) ||
      (tiktokUrl?.isNotEmpty ?? false) ||
      (youtubeUrl?.isNotEmpty ?? false) ||
      (webUrl?.isNotEmpty ?? false);

  Colegio copyWith({
    String? nombre,
    String? ciudad,
    String? logoUrl,
    bool? verificado,
    String? descripcion,
    String? direccion,
    int? anioFundacion,
    String? telefono,
    String? correoContacto,
    String? facebookUrl,
    String? instagramUrl,
    String? tiktokUrl,
    String? youtubeUrl,
    String? webUrl,
  }) {
    return Colegio(
      id: id,
      nombre: nombre ?? this.nombre,
      ciudad: ciudad ?? this.ciudad,
      logoUrl: logoUrl ?? this.logoUrl,
      verificado: verificado ?? this.verificado,
      descripcion: descripcion ?? this.descripcion,
      direccion: direccion ?? this.direccion,
      anioFundacion: anioFundacion ?? this.anioFundacion,
      telefono: telefono ?? this.telefono,
      correoContacto: correoContacto ?? this.correoContacto,
      facebookUrl: facebookUrl ?? this.facebookUrl,
      instagramUrl: instagramUrl ?? this.instagramUrl,
      tiktokUrl: tiktokUrl ?? this.tiktokUrl,
      youtubeUrl: youtubeUrl ?? this.youtubeUrl,
      webUrl: webUrl ?? this.webUrl,
    );
  }

  factory Colegio.fromJson(Map<String, dynamic> json) => Colegio(
        id: json['id'] as String,
        nombre: json['nombre'] as String? ?? '',
        ciudad: json['ciudad'] as String? ?? '',
        logoUrl: json['logo_url'] as String?,
        verificado: json['verificado'] as bool? ?? false,
        descripcion: json['descripcion'] as String?,
        direccion: json['direccion'] as String?,
        anioFundacion: json['anio_fundacion'] as int?,
        telefono: json['telefono'] as String?,
        correoContacto: json['correo_contacto'] as String?,
        facebookUrl: json['facebook_url'] as String?,
        instagramUrl: json['instagram_url'] as String?,
        tiktokUrl: json['tiktok_url'] as String?,
        youtubeUrl: json['youtube_url'] as String?,
        webUrl: json['web_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'nombre': nombre,
        'ciudad': ciudad,
        'logo_url': logoUrl,
        'verificado': verificado,
        'descripcion': descripcion,
        'direccion': direccion,
        'anio_fundacion': anioFundacion,
        'telefono': telefono,
        'correo_contacto': correoContacto,
        'facebook_url': facebookUrl,
        'instagram_url': instagramUrl,
        'tiktok_url': tiktokUrl,
        'youtube_url': youtubeUrl,
        'web_url': webUrl,
      };
}
