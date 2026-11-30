import 'package:flutter/material.dart';

import '../config/app_version.dart';
import '../controllers/sistema_controller.dart';
import '../models/cliente_entrada.dart';
import '../models/mesa.dart';
import '../routes/app_routes.dart';
import '../widgets/filtro_chip.dart';
import '../widgets/mesa_card.dart';
import '../widgets/theme_toggle_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({required this.controller, super.key});

  final SistemaController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  SistemaController get _controller => widget.controller;
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _pessoasController = TextEditingController(text: '1');
  final _emailController = TextEditingController();
  final _observacoesController = TextEditingController();
  TipoEntrada _tipoEntrada = TipoEntrada.filaEspera;
  int? _mesaReservaId;

  @override
  void dispose() {
    _nomeController.dispose();
    _telefoneController.dispose();
    _pessoasController.dispose();
    _emailController.dispose();
    _observacoesController.dispose();
    super.dispose();
  }

  void _mostrarMensagem(String mensagem, {bool erro = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensagem),
          backgroundColor: erro ? const Color(0xFFB3261E) : null,
        ),
      );
  }

  void _salvarEntrada() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final erro = _controller.adicionarEntrada(
      nome: _nomeController.text,
      telefone: _telefoneController.text,
      pessoas: int.parse(_pessoasController.text),
      email: _emailController.text,
      observacoes: _observacoesController.text,
      tipo: _tipoEntrada,
      mesaIdVinculada: _tipoEntrada == TipoEntrada.reserva
          ? _mesaReservaId
          : null,
    );
    if (erro != null) {
      _mostrarMensagem(erro, erro: true);
      return;
    }

    _formKey.currentState?.reset();
    _nomeController.clear();
    _telefoneController.clear();
    _pessoasController.text = '1';
    _emailController.clear();
    _observacoesController.clear();
    setState(() {
      _tipoEntrada = TipoEntrada.filaEspera;
      _mesaReservaId = null;
    });
    _mostrarMensagem('Entrada cadastrada com sucesso.');
  }

  void _chamar(ClienteEntrada entrada) {
    _controller.chamarEntrada(entrada.id);
    _mostrarMensagem('${entrada.nome} foi chamado(a).');
  }

  void _atender(ClienteEntrada entrada) {
    final erro = _controller.atenderEntrada(entrada.id);
    if (erro != null) {
      _mostrarMensagem(erro, erro: true);
      return;
    }
    _mostrarMensagem('${entrada.nome} foi acomodado(a) em uma mesa.');
  }

  void _aoSelecionarMesa(Mesa mesa) {
    if (_controller.modoEdicaoMesas) {
      _editarMesa(mesa);
      return;
    }

    final erro = _controller.alternarDisponibilidadeMesa(mesa.id);
    if (erro != null) {
      _mostrarMensagem(erro, erro: true);
    }
  }

  Future<void> _adicionarMesa() async {
    var proximoNumero = 1;
    while (_controller.mesas.any((mesa) => mesa.numero == proximoNumero)) {
      proximoNumero++;
    }
    final valores = await showDialog<_MesaFormDados>(
      context: context,
      builder: (_) => _MesaFormDialog(numeroInicial: proximoNumero),
    );

    if (!mounted || valores == null) return;
    final erro = _controller.adicionarMesa(
      numero: valores.numero,
      capacidade: valores.capacidade,
    );
    _mostrarMensagem(
      erro ?? 'Mesa ${valores.numero} adicionada.',
      erro: erro != null,
    );
  }

  Future<void> _excluirMesa(Mesa mesa) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Excluir mesa ${mesa.numero}?'),
        content: const Text('Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('CANCELAR'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('EXCLUIR'),
          ),
        ],
      ),
    );
    if (!mounted || confirmar != true) return;

    final erro = _controller.excluirMesa(mesa.id);
    _mostrarMensagem(
      erro ?? 'Mesa ${mesa.numero} excluída.',
      erro: erro != null,
    );
  }

  Future<void> _editarMesa(Mesa mesa) async {
    if (!_controller.modoEdicaoMesas) return;
    if (mesa.bloqueadaParaEdicaoDireta) {
      _mostrarMensagem(
        'Mesas reservadas ou em espera não podem ser editadas.',
        erro: true,
      );
      return;
    }

    final valores = await showDialog<_MesaFormDados>(
      context: context,
      builder: (_) => _MesaFormDialog(mesa: mesa),
    );
    if (!mounted || valores == null) return;

    final erro = _controller.atualizarMesa(
      mesaId: mesa.id,
      numero: valores.numero,
      capacidade: valores.capacidade,
      observacao: valores.observacao,
      status: valores.status,
    );
    _mostrarMensagem(erro ?? 'Mesa atualizada.', erro: erro != null);
  }

  String? _validarInteiro(String? value) {
    final numero = int.tryParse(value ?? '');
    if (numero == null || numero < 1) return 'Informe um valor maior que zero.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              SizedBox(
                width: 38,
                height: 38,
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/empiricu.jpeg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Flexible(
                child: Text(
                  'MATSURI  |  EMPIRICUS SYSTEM',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            ThemeToggleButton(controller: _controller),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: Text(
                  AppVersion.version,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Sair',
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, AppRoutes.login),
              icon: const Icon(Icons.logout),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final mapa = _buildMapaCard();
            final painel = Column(
              children: [
                _buildFormularioCard(),
                const SizedBox(height: 16),
                _buildListaCard(
                  titulo: 'Fila de espera',
                  entradas: _controller.filaDeEspera,
                  tipo: TipoEntrada.filaEspera,
                ),
                const SizedBox(height: 16),
                _buildListaCard(
                  titulo: 'Reservas',
                  entradas: _controller.reservas,
                  tipo: TipoEntrada.reserva,
                ),
              ],
            );

            if (constraints.maxWidth >= 900) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: mapa),
                    const SizedBox(width: 20),
                    Expanded(flex: 2, child: painel),
                  ],
                ),
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [mapa, const SizedBox(height: 16), painel],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMapaCard() {
    final theme = Theme.of(context);
    final filtros = [
      (MesaStatus.disponivel, 'Livre', const Color(0xFF4ADE80)),
      (MesaStatus.ocupada, 'Ocupada', const Color(0xFFF87171)),
      (MesaStatus.reservada, 'Reservada', const Color(0xFF60A5FA)),
      (MesaStatus.emEspera, 'Em espera', const Color(0xFFFBBF24)),
    ];

    return _PainelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'MAPA DE MESAS',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              FilledButton.tonal(
                onPressed: _controller.alternarModoEdicaoMesas,
                style: FilledButton.styleFrom(
                  elevation: 3,
                  minimumSize: const Size(96, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _controller.modoEdicaoMesas
                          ? Icons.check
                          : Icons.edit_outlined,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(_controller.modoEdicaoMesas ? 'Concluir' : 'Edição'),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: 'Adicionar mesa',
                child: SizedBox.square(
                  dimension: 44,
                  child: FilledButton.tonal(
                    onPressed: _adicionarMesa,
                    style: FilledButton.styleFrom(
                      elevation: 3,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Icon(Icons.add),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final (status, label, color) in filtros)
                FiltroChip(
                  label: label,
                  color: color,
                  count: _controller.contarMesas(status),
                  selected: _controller.filtroStatus == status,
                  onTap: () => _controller.definirFiltro(status),
                ),
              if (_controller.filtroStatus != null)
                TextButton(
                  onPressed: () => _controller.definirFiltro(null),
                  child: const Text('Mostrar todas'),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _controller.modoEdicaoMesas
                ? 'Selecione uma mesa livre ou ocupada para modificar; use o ícone de exclusão para removê-la.'
                : 'Clique em uma mesa para alternar sua disponibilidade.',
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _controller.mesasFiltradas.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 190,
              mainAxisExtent: 118,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final mesa = _controller.mesasFiltradas[index];
              return MesaCard(
                mesa: mesa,
                modoEdicao: _controller.modoEdicaoMesas,
                onTap:
                    mesa.bloqueadaParaEdicaoDireta &&
                        _controller.modoEdicaoMesas
                    ? null
                    : () => _aoSelecionarMesa(mesa),
                onExcluir: mesa.bloqueadaParaEdicaoDireta
                    ? null
                    : () => _excluirMesa(mesa),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFormularioCard() {
    final pessoas = int.tryParse(_pessoasController.text) ?? 1;
    final mesasPossiveis = _controller.mesasDisponiveis
        .where((mesa) => mesa.capacidade >= pessoas)
        .toList();
    final mesaReservaId =
        mesasPossiveis.any((mesa) => mesa.id == _mesaReservaId)
        ? _mesaReservaId
        : null;

    return _PainelCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Nova entrada',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'Cadastre clientes na espera ou registre uma reserva.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 16),
            SegmentedButton<TipoEntrada>(
              segments: const [
                ButtonSegment(
                  value: TipoEntrada.filaEspera,
                  label: Text('Espera'),
                  icon: Icon(Icons.hourglass_bottom),
                ),
                ButtonSegment(
                  value: TipoEntrada.reserva,
                  label: Text('Reserva'),
                  icon: Icon(Icons.event_available_outlined),
                ),
              ],
              selected: {_tipoEntrada},
              onSelectionChanged: (selection) => setState(() {
                _tipoEntrada = selection.first;
                _mesaReservaId = null;
              }),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nomeController,
              decoration: const InputDecoration(
                labelText: 'Nome do cliente *',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Informe o nome do cliente.'
                  : null,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _telefoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Telefone',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _pessoasController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Pessoas *'),
                    onChanged: (value) => setState(() {
                      final quantidade = int.tryParse(value);
                      final mesaSelecionada = mesasPossiveis.where(
                        (mesa) => mesa.id == _mesaReservaId,
                      );
                      if (quantidade == null ||
                          mesaSelecionada.isEmpty ||
                          mesaSelecionada.first.capacidade < quantidade) {
                        _mesaReservaId = null;
                      }
                    }),
                    validator: _validarInteiro,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                prefixIcon: Icon(Icons.alternate_email),
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _observacoesController,
              decoration: const InputDecoration(
                labelText: 'Observações',
                hintText: 'Alergias, preferências...',
                prefixIcon: Icon(Icons.notes),
              ),
              maxLines: 2,
            ),
            if (_tipoEntrada == TipoEntrada.reserva) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<int?>(
                key: ValueKey<int?>(mesaReservaId),
                initialValue: mesaReservaId,
                decoration: const InputDecoration(
                  labelText: 'Mesa vinculada (opcional)',
                  prefixIcon: Icon(Icons.table_restaurant_outlined),
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Sem mesa fixa'),
                  ),
                  for (final mesa in mesasPossiveis)
                    DropdownMenuItem<int?>(
                      value: mesa.id,
                      child: Text(
                        'Mesa ${mesa.numero} • ${mesa.capacidade} lugares',
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _mesaReservaId = value),
              ),
            ],
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _salvarEntrada,
              icon: const Icon(Icons.add),
              label: Text(
                _tipoEntrada == TipoEntrada.reserva
                    ? 'Cadastrar reserva'
                    : 'Adicionar à espera',
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListaCard({
    required String titulo,
    required List<ClienteEntrada> entradas,
    required TipoEntrada tipo,
  }) {
    final theme = Theme.of(context);
    return _PainelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  titulo,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              _ContadorPill(count: entradas.length),
            ],
          ),
          const SizedBox(height: 10),
          if (entradas.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                tipo == TipoEntrada.reserva
                    ? 'Nenhuma reserva cadastrada.'
                    : 'Nenhum cliente aguardando.',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            )
          else
            for (final entrada in entradas)
              _EntradaCard(
                entrada: entrada,
                tipo: tipo,
                mesa: _mesaVinculada(entrada),
                onChamar: () => _chamar(entrada),
                onAtender: () => _atender(entrada),
                onExcluir: () => _controller.excluirEntrada(entrada.id),
              ),
        ],
      ),
    );
  }

  Mesa? _mesaVinculada(ClienteEntrada entrada) {
    final mesaId = entrada.mesaIdVinculada;
    if (mesaId == null) return null;
    for (final mesa in _controller.mesas) {
      if (mesa.id == mesaId) return mesa;
    }
    return null;
  }
}

class _PainelCard extends StatelessWidget {
  const _PainelCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.dividerColor),
      ),
      child: Padding(padding: const EdgeInsets.all(18), child: child),
    );
  }
}

class _EntradaCard extends StatelessWidget {
  const _EntradaCard({
    required this.entrada,
    required this.tipo,
    required this.mesa,
    required this.onChamar,
    required this.onAtender,
    required this.onExcluir,
  });

  final ClienteEntrada entrada;
  final TipoEntrada tipo;
  final Mesa? mesa;
  final VoidCallback onChamar;
  final VoidCallback onAtender;
  final VoidCallback onExcluir;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = tipo == TipoEntrada.reserva
        ? const Color(0xFF60A5FA)
        : const Color(0xFFFBBF24);
    final mesaNumero = mesa?.numero;

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: entrada.chamado
              ? color.withValues(alpha: 0.55)
              : theme.dividerColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  entrada.nome,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${entrada.pessoas} ${entrada.pessoas == 1 ? 'pessoa' : 'pessoas'}',
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            [
              if (entrada.telefone.isNotEmpty) entrada.telefone,
              if (entrada.email.isNotEmpty) entrada.email,
              if (tipo == TipoEntrada.reserva)
                mesaNumero == null ? 'Sem mesa fixa' : 'Mesa $mesaNumero',
            ].join(' • '),
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          if (entrada.observacoes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              entrada.observacoes,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              TextButton.icon(
                onPressed: entrada.chamado ? null : onChamar,
                icon: Icon(
                  entrada.chamado ? Icons.notifications_active : Icons.campaign,
                  size: 16,
                ),
                label: Text(entrada.chamado ? 'Chamado' : 'Chamar'),
              ),
              TextButton.icon(
                onPressed: onAtender,
                icon: const Icon(Icons.check_circle_outline, size: 16),
                label: const Text('Atender'),
              ),
              TextButton.icon(
                onPressed: onExcluir,
                icon: const Icon(Icons.delete_outline, size: 16),
                label: const Text('Excluir'),
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContadorPill extends StatelessWidget {
  const _ContadorPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _MesaFormDialog extends StatefulWidget {
  const _MesaFormDialog({this.mesa, this.numeroInicial});

  final Mesa? mesa;
  final int? numeroInicial;

  @override
  State<_MesaFormDialog> createState() => _MesaFormDialogState();
}

class _MesaFormDialogState extends State<_MesaFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _numeroController;
  late final TextEditingController _capacidadeController;
  late final TextEditingController _observacaoController;
  late MesaStatus _status;

  @override
  void initState() {
    super.initState();
    _numeroController = TextEditingController(
      text: '${widget.mesa?.numero ?? widget.numeroInicial ?? 1}',
    );
    _capacidadeController = TextEditingController(
      text: '${widget.mesa?.capacidade ?? 4}',
    );
    _observacaoController = TextEditingController(
      text: widget.mesa?.observacao ?? '',
    );
    _status = widget.mesa?.status ?? MesaStatus.disponivel;
  }

  @override
  void dispose() {
    _numeroController.dispose();
    _capacidadeController.dispose();
    _observacaoController.dispose();
    super.dispose();
  }

  String? _validarInteiro(String? value) {
    final number = int.tryParse(value ?? '');
    if (number == null || number < 1) {
      return 'Informe um valor maior que zero.';
    }
    return null;
  }

  void _salvar() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      _MesaFormDados(
        numero: int.parse(_numeroController.text),
        capacidade: int.parse(_capacidadeController.text),
        observacao: _observacaoController.text,
        status: _status,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mesa = widget.mesa;
    final isEditing = mesa != null;

    return AlertDialog(
      title: Text(mesa == null ? 'Nova mesa' : 'Editar mesa ${mesa.numero}'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _numeroController,
                      decoration: const InputDecoration(labelText: 'Número'),
                      keyboardType: TextInputType.number,
                      validator: _validarInteiro,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _capacidadeController,
                      decoration: const InputDecoration(
                        labelText: 'Capacidade',
                      ),
                      keyboardType: TextInputType.number,
                      validator: _validarInteiro,
                    ),
                  ),
                ],
              ),
              if (isEditing) ...[
                const SizedBox(height: 14),
                TextFormField(
                  controller: _observacaoController,
                  decoration: const InputDecoration(
                    labelText: 'Observação',
                    hintText: 'Informações adicionais',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<MesaStatus>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    DropdownMenuItem(
                      value: MesaStatus.disponivel,
                      child: Text('Livre'),
                    ),
                    DropdownMenuItem(
                      value: MesaStatus.ocupada,
                      child: Text('Ocupada'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _status = value);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CANCELAR'),
        ),
        FilledButton(
          onPressed: _salvar,
          child: Text(isEditing ? 'SALVAR' : 'ADICIONAR'),
        ),
      ],
    );
  }
}

class _MesaFormDados {
  const _MesaFormDados({
    required this.numero,
    required this.capacidade,
    required this.observacao,
    required this.status,
  });

  final int numero;
  final int capacidade;
  final String observacao;
  final MesaStatus status;
}
