enum EstadoAsistencia { voy, talVez, noPuedo }

class Evento {
  final String id;
  final String promocionId;
  final String? seccionId;
  final String titulo;
  final DateTime fecha;
  final String lugar;
  final String descripcion;
  final String creadoPor;

  const Evento({
    required this.id,
    required this.promocionId,
    this.seccionId,
    required this.titulo,
    required this.fecha,
    required this.lugar,
    required this.descripcion,
    required this.creadoPor,
  });

  factory Evento.fromJson(Map<String, dynamic> json) => Evento(
        id: json['id'] as String,
        promocionId: json['promocion_id'] as String,
        seccionId: json['seccion_id'] as String?,
        titulo: json['titulo'] as String? ?? '',
        fecha: DateTime.parse(json['fecha'] as String).toLocal(),
        lugar: json['lugar'] as String? ?? '',
        descripcion: json['descripcion'] as String? ?? '',
        creadoPor: json['creado_por'] as String? ?? '',
      );
}

class AsistenciaEvento {
  final String id;
  final String eventoId;
  final String usuarioId;
  final EstadoAsistencia estado;

  const AsistenciaEvento({
    required this.id,
    required this.eventoId,
    required this.usuarioId,
    required this.estado,
  });

  static EstadoAsistencia parseEstado(String? raw) {
    switch (raw) {
      case 'voy':
        return EstadoAsistencia.voy;
      case 'tal_vez':
        return EstadoAsistencia.talVez;
      default:
        return EstadoAsistencia.noPuedo;
    }
  }

  static String estadoToDb(EstadoAsistencia estado) {
    switch (estado) {
      case EstadoAsistencia.voy:
        return 'voy';
      case EstadoAsistencia.talVez:
        return 'tal_vez';
      case EstadoAsistencia.noPuedo:
        return 'no_puedo';
    }
  }

  factory AsistenciaEvento.fromJson(Map<String, dynamic> json) =>
      AsistenciaEvento(
        id: json['id'] as String,
        eventoId: json['evento_id'] as String,
        usuarioId: json['usuario_id'] as String,
        estado: parseEstado(json['estado'] as String?),
      );
}
