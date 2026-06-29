import 'package:flutter/material.dart';

import '../models/solicitacao_auditoria_model.dart';
import '../services/auditoria_documental_service.dart';
import 'auditoria_detail_page.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuditoriaDocumentalService _service = AuditoriaDocumentalService();

  List<SolicitacaoAuditoriaModel> _auditorias = [];
  bool _isLoading = true;
  String? _errorMessage;

  final TextEditingController _buscaController = TextEditingController();
  String _textoBusca = '';
  String _statusSelecionado = 'TODOS';

  final List<String> _statusOptions = [
    'TODOS',
    'EM_EDICAO',
    'EM_ANALISE',
    'CORRECAO_SOLICITADA',
    'APROVADO',
  ];

  @override
  void initState() {
    super.initState();
    _carregarAuditorias();
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _carregarAuditorias() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final auditorias = await _service.listarProcessosPrototipo();

      setState(() {
        _auditorias = auditorias;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  List<SolicitacaoAuditoriaModel> get _auditoriasFiltradas {
    return _auditorias.where((audit) {
      final busca = _textoBusca.trim().toLowerCase();

      final combinaStatus = _statusSelecionado == 'TODOS' ||
          audit.status == _statusSelecionado;

      final textoCompleto = [
        audit.nomeGranja,
        audit.codigoEstabelecimento,
        audit.municipio,
        audit.nomeNucleo,
        audit.nomeSitio,
        audit.status,
        audit.acao,
      ].whereType<String>().join(' ').toLowerCase();

      final combinaBusca = busca.isEmpty || textoCompleto.contains(busca);

      return combinaStatus && combinaBusca;
    }).toList();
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

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  void _abrirDetalhe(SolicitacaoAuditoriaModel audit) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AuditoriaDetailPage(
          auditoriaId: audit.id,
        ),
      ),
    );
  }

  Widget _buildFiltros() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Column(
        children: [
          TextField(
            controller: _buscaController,
            decoration: InputDecoration(
              labelText: 'Buscar processo',
              hintText: 'Granja, município, núcleo, sítio ou código',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _textoBusca.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _buscaController.clear();
                  setState(() {
                    _textoBusca = '';
                  });
                },
              )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (value) {
              setState(() {
                _textoBusca = value;
              });
            },
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _statusSelecionado,
            decoration: InputDecoration(
              labelText: 'Filtrar por status',
              prefixIcon: const Icon(Icons.filter_list),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: _statusOptions.map((status) {
              return DropdownMenuItem<String>(
                value: status,
                child: Text(
                  status == 'TODOS' ? 'Todos os status' : _formatarStatus(status),
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                _statusSelecionado = value;
              });
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auditoriasFiltradas = _auditoriasFiltradas;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Auditorias'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _carregarAuditorias,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFiltros(),
          Expanded(
            child: _buildBody(auditoriasFiltradas),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(List<SolicitacaoAuditoriaModel> auditoriasFiltradas) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Erro ao carregar dados:\n$_errorMessage',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _carregarAuditorias,
                child: const Text('TENTAR NOVAMENTE'),
              ),
            ],
          ),
        ),
      );
    }

    if (_auditorias.isEmpty) {
      return const Center(
        child: Text('Nenhum processo encontrado.'),
      );
    }

    if (auditoriasFiltradas.isEmpty) {
      return const Center(
        child: Text('Nenhum processo encontrado para os filtros selecionados.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: auditoriasFiltradas.length,
      itemBuilder: (context, index) {
        final audit = auditoriasFiltradas[index];

        return Card(
          elevation: 4,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _abrirDetalhe(audit),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          audit.nomeGranja ?? 'Granja não informada',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(audit.status).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _getStatusColor(audit.status),
                          ),
                        ),
                        child: Text(
                          _formatarStatus(audit.status),
                          style: TextStyle(
                            color: _getStatusColor(audit.status),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (audit.codigoEstabelecimento != null &&
                      audit.codigoEstabelecimento!.isNotEmpty)
                    Text(
                      'Cód: ${audit.codigoEstabelecimento}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${audit.municipio ?? 'N/A'} - ${audit.nomeSitio ?? ''}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (audit.nomeNucleo != null && audit.nomeNucleo!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.business,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Núcleo: ${audit.nomeNucleo}',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Solicitado em: ${_formatarData(audit.dataHoraSolicitacao)}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => _abrirDetalhe(audit),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF2E7D32)),
                        foregroundColor: const Color(0xFF2E7D32),
                      ),
                      child: Text(
                        audit.acao == 'EDITAR' ? 'EDITAR' : 'VER DETALHES',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}