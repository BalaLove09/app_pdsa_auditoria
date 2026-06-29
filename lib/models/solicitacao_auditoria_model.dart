class SolicitacaoAuditoriaModel {
  final int id;
  final int? idGranja;
  final int? idSitio;
  final int? autorSolicitacao;
  final String? dataHoraSolicitacao;
  final bool? ativo;
  final String? motivoCorrecao;
  final String? uuid;
  final String status;
  final String? nomeGranja;
  final String? municipio;
  final String? codigoEstabelecimento;
  final String? nomeNucleo;
  final String? nomeSitio;
  final String? acao;

  SolicitacaoAuditoriaModel({
    required this.id,
    this.idGranja,
    this.idSitio,
    this.autorSolicitacao,
    this.dataHoraSolicitacao,
    this.ativo,
    this.motivoCorrecao,
    this.uuid,
    required this.status,
    this.nomeGranja,
    this.municipio,
    this.codigoEstabelecimento,
    this.nomeNucleo,
    this.nomeSitio,
    this.acao,
  });

  factory SolicitacaoAuditoriaModel.fromJson(Map<String, dynamic> json) {
    return SolicitacaoAuditoriaModel(
      id: _parseInt(json['id']) ?? 0,
      idGranja: _parseInt(json['idGranja']),
      idSitio: _parseInt(json['idSitio']),
      autorSolicitacao: _parseInt(json['autorSolicitacao']),
      dataHoraSolicitacao: json['dataHoraSolicitacao']?.toString(),
      ativo: json['ativo'] is bool ? json['ativo'] : null,
      motivoCorrecao: json['motivoCorrecao']?.toString(),
      uuid: json['uuid']?.toString(),
      status: json['status']?.toString() ?? 'EM_EDICAO',
      nomeGranja: json['nomeGranja']?.toString(),
      municipio: json['municipio']?.toString(),
      codigoEstabelecimento: json['codigoEstabelecimento']?.toString(),
      nomeNucleo: json['nomeNucleo']?.toString(),
      nomeSitio: json['nomeSitio']?.toString(),
      acao: json['acao']?.toString(),
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }
}