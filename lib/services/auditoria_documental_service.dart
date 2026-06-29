import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/solicitacao_auditoria_model.dart';
import '../models/timeline_evento_auditoria_model.dart';

class AuditoriaDocumentalService {
  Future<List<SolicitacaoAuditoriaModel>> listarProcessosPrototipo() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.auditoriaBaseUrl}/listagem-prototipo'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        return data
            .map((json) => SolicitacaoAuditoriaModel.fromJson(json))
            .toList();
      }

      throw Exception(
        'Erro ao carregar listagem protótipo: ${response.statusCode} - ${response.body}',
      );
    } catch (e) {
      throw Exception('Falha na conexão com o servidor: $e');
    }
  }

  Future<SolicitacaoAuditoriaModel> buscarDetalhe(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.auditoriaBaseUrl}/detalhe/$id'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return SolicitacaoAuditoriaModel.fromJson(json.decode(response.body));
      }

      throw Exception(
        'Erro ao carregar detalhe: ${response.statusCode} - ${response.body}',
      );
    } catch (e) {
      throw Exception('Falha na conexão com o servidor: $e');
    }
  }

  Future<List<TimelineEventoAuditoriaModel>> buscarTimeline(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.auditoriaBaseUrl}/detalhe/$id/timeline'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        return data
            .map((json) => TimelineEventoAuditoriaModel.fromJson(json))
            .toList();
      }

      throw Exception(
        'Erro ao carregar timeline: ${response.statusCode} - ${response.body}',
      );
    } catch (e) {
      throw Exception('Falha na conexão com o servidor: $e');
    }
  }
}