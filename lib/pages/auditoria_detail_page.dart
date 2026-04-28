import 'package:flutter/material.dart';

import '../models/auditoria.dart';

class AuditoriaDetailPage extends StatelessWidget {
  final Auditoria auditoria;

  const AuditoriaDetailPage({super.key, required this.auditoria});

  Color _getStatusColor(String status) {
    switch (status) {
      case 'EM EDIÇÃO':
        return Colors.blue;
      case 'ENVIADA PARA ANÁLISE':
        return Colors.orange;
      case 'CORREÇÃO SOLICITADA':
        return Colors.red;
      case 'APROVADA':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes da Auditoria')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 0,
              color: const Color(0xFFF1F8E9),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      auditoria.nomeGranja,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(Icons.location_on, 'Município', auditoria.municipio),
                    _buildDetailRow(Icons.person, 'Responsável Técnico', auditoria.responsavelTecnico),
                    _buildDetailRow(Icons.calendar_today, 'Data da Solicitação', auditoria.dataSolicitacao),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _getStatusColor(auditoria.status),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        auditoria.status,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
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
            _buildTimelineItem('Abertura do Processo', 'Iniciado pelo RT', true),
            _buildTimelineItem('Envio de Documentos', 'Aguardando upload', auditoria.status != 'EM EDIÇÃO'),
            _buildTimelineItem('Análise Técnica', 'Verificação pelo PDSA', 
                auditoria.status == 'APROVADA' || auditoria.status == 'CORREÇÃO SOLICITADA'),
            _buildTimelineItem('Resultado Final', 'Aprovação ou Rejeição', auditoria.status == 'APROVADA'),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(String title, String subtitle, bool isCompleted) {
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
              child: isCompleted ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
            ),
            Container(
              width: 2,
              height: 40,
              color: Colors.grey[300],
            ),
          ],
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isCompleted ? Colors.black : Colors.grey)),
            Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ],
        ),
      ],
    );
  }
}
