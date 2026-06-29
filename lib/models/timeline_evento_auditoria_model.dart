class TimelineEventoAuditoriaModel {
  final int id;
  final int? idAuditoriaDocumental;
  final String? status;
  final String? tipoEvento;
  final String? descricao;
  final String? motivo;
  final String? dataHora;
  final String? usuarioNome;

  TimelineEventoAuditoriaModel({
    required this.id,
    this.idAuditoriaDocumental,
    this.status,
    this.tipoEvento,
    this.descricao,
    this.motivo,
    this.dataHora,
    this.usuarioNome,
  });

  factory TimelineEventoAuditoriaModel.fromJson(Map<String, dynamic> json) {
    return TimelineEventoAuditoriaModel(
      id: _parseInt(json['id']) ?? 0,
      idAuditoriaDocumental: _parseInt(json['idAuditoriaDocumental']),
      status: json['status']?.toString(),
      tipoEvento: json['tipoEvento']?.toString(),
      descricao: json['descricao']?.toString(),
      motivo: json['motivo']?.toString(),
      dataHora: json['dataHora']?.toString(),
      usuarioNome: json['usuarioNome']?.toString(),
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }
}