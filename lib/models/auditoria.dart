class Auditoria {
  final int? id;
  final String nomeGranja;
  final String municipio;
  final String responsavelTecnico;
  final String status;
  final String dataSolicitacao;

  Auditoria({
    this.id,
    required this.nomeGranja,
    required this.municipio,
    required this.responsavelTecnico,
    required this.status,
    required this.dataSolicitacao,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome_granja': nomeGranja,
      'municipio': municipio,
      'responsavel_tecnico': responsavelTecnico,
      'status': status,
      'data_solicitacao': dataSolicitacao,
    };
  }

  factory Auditoria.fromMap(Map<String, dynamic> map) {
    return Auditoria(
      id: map['id'],
      nomeGranja: map['nome_granja'],
      municipio: map['municipio'],
      responsavelTecnico: map['responsavel_tecnico'],
      status: map['status'],
      dataSolicitacao: map['data_solicitacao'],
    );
  }
}
