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
}
