import 'package:flutter/material.dart';

import '../models/solicitacao_auditoria_model.dart';
import '../models/timeline_evento_auditoria_model.dart';
import '../services/auditoria_documental_service.dart';

class AuditoriaDetailPage extends StatefulWidget {
  final int auditoriaId;

  const AuditoriaDetailPage({
    super.key,
    required this.auditoriaId,
  });

  @override
  State<AuditoriaDetailPage> createState() => _AuditoriaDetailPageState();
}

class _AuditoriaDetailPageState extends State<AuditoriaDetailPage> {
  final AuditoriaDocumentalService _service = AuditoriaDocumentalService();

  SolicitacaoAuditoriaModel? _auditoria;
  List<TimelineEventoAuditoriaModel> _timeline = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final detalhe = await _service.buscarDetalhe(widget.auditoriaId);
      final timeline = await _service.buscarTimeline(widget.auditoriaId);

      setState(() {
        _auditoria = detalhe;
        _timeline = timeline;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'EM_EDICAO':
        return Colors.amber;
      case 'EM_ANALISE':
        return Colors.blue;
      case 'CORRECAO_SOLICITADA':
        return Colors.red;
      case 'APROVADO':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _formatarStatus(String status) {
    return status.replaceAll('_', ' ');
  }

  String _formatarData(String? data) {
    if (data == null || data.isEmpty) {
      return 'N/A';
    }

    try {
      final dateTime = DateTime.parse(data);
      final dia = dateTime.day.toString().padLeft(2, '0');
      final mes = dateTime.month.toString().padLeft(2, '0');
      final ano = dateTime.year.toString();

      return '$dia/$mes/$ano';
    } catch (_) {
      if (data.length >= 10) {
        final partes = data.substring(0, 10).split('-');

        if (partes.length == 3) {
          return '${partes[2]}/${partes[1]}/${partes[0]}';
        }
      }

      return data;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da Auditoria'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 60, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                'Erro:\n$_errorMessage',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _carregarDados,
                child: const Text('Tentar Novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final audit = _auditoria;

    if (audit == null) {
      return const Center(
        child: Text('Auditoria não encontrada.'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 0,
            color: const Color(0xFFF1F8E9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    audit.nomeGranja ?? 'Granja não informada',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    Icons.location_on,
                    'Município',
                    audit.municipio ?? 'N/A',
                  ),
                  _buildDetailRow(
                    Icons.business,
                    'Núcleo/Sítio',
                    '${audit.nomeNucleo ?? 'N/A'} / ${audit.nomeSitio ?? 'N/A'}',
                  ),
                  if (audit.codigoEstabelecimento != null &&
                      audit.codigoEstabelecimento!.isNotEmpty)
                    _buildDetailRow(
                      Icons.confirmation_number,
                      'Código Estabelecimento',
                      audit.codigoEstabelecimento!,
                    ),
                  _buildDetailRow(
                    Icons.calendar_today,
                    'Data da Solicitação',
                    _formatarData(audit.dataHoraSolicitacao),
                  ),
                  if (audit.motivoCorrecao != null &&
                      audit.motivoCorrecao!.isNotEmpty)
                    _buildDetailRow(
                      Icons.warning,
                      'Motivo Correção',
                      audit.motivoCorrecao!,
                      color: Colors.red,
                    ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getStatusColor(audit.status),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _formatarStatus(audit.status),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Linha do Tempo do Processo',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          if (_timeline.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text('Nenhum evento registrado.'),
              ),
            )
          else
            ..._timeline.map(
                  (evento) => _buildTimelineItem(
                evento.tipoEvento ?? 'Evento',
                '${evento.descricao ?? ''}\nPor: ${evento.usuarioNome ?? 'Sistema'}',
                _formatarData(evento.dataHora),
                true,
              ),
            ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('VOLTAR PARA LISTAGEM'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
      IconData icon,
      String label,
      String value, {
        Color? color,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color ?? Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
      String title,
      String subtitle,
      String date,
      bool isCompleted,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isCompleted ? const Color(0xFF2E7D32) : Colors.grey[300],
                shape: BoxShape.circle,
              ),
              child: isCompleted
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
            Container(
              width: 2,
              height: 60,
              color: Colors.grey[300],
            ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              Text(
                date,
                style: const TextStyle(fontSize: 10, color: Colors.blueGrey),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }
}