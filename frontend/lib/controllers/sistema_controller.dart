import 'package:flutter/material.dart';

import 'dart:async';

import '../models/cliente_entrada.dart';
import '../models/mesa.dart';
import '../services/api_service.dart';

class SistemaController extends ChangeNotifier {
  SistemaController()
    : _mesas = [
        Mesa(id: 1, numero: 1, capacidade: 4),
        Mesa(
          id: 2,
          numero: 2,
          capacidade: 2,
          status: MesaStatus.ocupada,
          clienteAtual: 'Lucas',
        ),
        Mesa(id: 3, numero: 3, capacidade: 4),
        Mesa(
          id: 4,
          numero: 4,
          capacidade: 6,
          status: MesaStatus.reservada,
          clienteAtual: 'Takeshi Yamamoto',
        ),
        Mesa(
          id: 5,
          numero: 5,
          capacidade: 2,
          status: MesaStatus.ocupada,
          clienteAtual: 'Ana',
        ),
        Mesa(id: 6, numero: 6, capacidade: 4),
        Mesa(
          id: 7,
          numero: 7,
          capacidade: 4,
          status: MesaStatus.ocupada,
          clienteAtual: 'Carlos',
        ),
        Mesa(id: 8, numero: 8, capacidade: 6),
        Mesa(
          id: 9,
          numero: 9,
          capacidade: 2,
          status: MesaStatus.reservada,
          clienteAtual: 'Maria Santos',
        ),
        Mesa(
          id: 10,
          numero: 10,
          capacidade: 4,
          status: MesaStatus.emEspera,
          clienteAtual: 'Aguardando liberação',
        ),
      ],
      _entradas = [
        ClienteEntrada(
          id: 47,
          nome: 'Takeshi Yamamoto',
          telefone: '(45) 99888-1111',
          pessoas: 4,
          email: 'takeshi@email.com',
          observacoes: '',
          tipo: TipoEntrada.reserva,
          mesaIdVinculada: 4,
        ),
        ClienteEntrada(
          id: 48,
          nome: 'Maria Santos',
          telefone: '(45) 97777-2222',
          pessoas: 2,
          email: 'maria@email.com',
          observacoes: '',
          tipo: TipoEntrada.reserva,
          mesaIdVinculada: 9,
        ),
        ClienteEntrada(
          id: 49,
          nome: 'João Oliveira',
          telefone: '(45) 96666-3333',
          pessoas: 4,
          email: 'joao@email.com',
          observacoes: 'Prefere mesa próxima à janela.',
          tipo: TipoEntrada.filaEspera,
        ),
        ClienteEntrada(
          id: 50,
          nome: 'Mariana Costa',
          telefone: '(45) 95555-4444',
          pessoas: 2,
          email: 'mariana@email.com',
          observacoes: '',
          tipo: TipoEntrada.filaEspera,
        ),
      ];
  final ApiService _api = ApiService();
  final int _restaurantId = 1;
  bool _apiLoaded = false;

  bool get apiLoaded => _apiLoaded;

  Future<String?> login(String email, String password) async {
    if (email.toLowerCase() == 'teste@empiricus.com' &&
        password == 'senha123') {
      _apiLoaded = false;
      notifyListeners();
      return null;
    }
    try {
      await _api.login(email, password);
      await _carregarDados();
      return null;
    } on ApiException catch (error) {
      return error.message;
    } catch (_) {
      return 'Não foi possível conectar ao servidor.';
    }
  }

  Future<void> _carregarDados() async {
    try {
      final mesas = await _api.listarMesas(_restaurantId);
      final fila = await _api.listarFila(_restaurantId);
      _mesas
        ..clear()
        ..addAll(
          mesas.map((json) {
            final mesa = json as Map<String, dynamic>;
            final status = _mesaStatus(mesa['status'] as String);
            final numero =
                int.tryParse(mesa['tableNumber']?.toString() ?? '') ??
                mesa['id'] as int;
            return Mesa(
              id: mesa['id'] as int,
              numero: numero,
              capacidade: mesa['capacidade'] as int,
              status: status,
            );
          }),
        );
      _entradas
        ..clear()
        ..addAll(
          fila.map((json) {
            final entrada = json as Map<String, dynamic>;
            return ClienteEntrada(
              id: entrada['id'] as int,
              nome: entrada['nome'] as String,
              telefone: entrada['telefone'] as String,
              pessoas: entrada['quantidadePessoas'] as int,
              email: entrada['email'] as String,
              observacoes: '',
              tipo: TipoEntrada.filaEspera,
            );
          }),
        );
      _apiLoaded = true;
      notifyListeners();
    } on ApiException {
      rethrow;
    }
  }

  MesaStatus _mesaStatus(String status) => switch (status) {
    'OCUPADO' => MesaStatus.ocupada,
    'RESERVADO' => MesaStatus.reservada,
    'EM_ESPERA' => MesaStatus.emEspera,
    _ => MesaStatus.disponivel,
  };

  String _statusApi(MesaStatus status) => switch (status) {
    MesaStatus.disponivel => 'LIVRE',
    MesaStatus.ocupada => 'OCUPADO',
    MesaStatus.reservada => 'RESERVADO',
    MesaStatus.emEspera => 'EM_ESPERA',
  };

  final List<Mesa> _mesas;
  final List<ClienteEntrada> _entradas;
  MesaStatus? _filtroStatus;
  int _proximoId = 51;
  int _proximoIdMesa = 11;
  ThemeMode _themeMode = ThemeMode.dark;
  bool _modoEdicaoMesas = false;

  List<Mesa> get mesas => List.unmodifiable(_mesas);
  List<ClienteEntrada> get entradas => List.unmodifiable(_entradas);
  MesaStatus? get filtroStatus => _filtroStatus;
  ThemeMode get themeMode => _themeMode;
  bool get modoEdicaoMesas => _modoEdicaoMesas;

  List<ClienteEntrada> get filaDeEspera => List.unmodifiable(
    _entradas.where((entrada) => entrada.tipo == TipoEntrada.filaEspera),
  );

  List<ClienteEntrada> get reservas => List.unmodifiable(
    _entradas.where((entrada) => entrada.tipo == TipoEntrada.reserva),
  );

  List<Mesa> get mesasDisponiveis => List.unmodifiable(
    _mesas.where((mesa) => mesa.status == MesaStatus.disponivel),
  );

  List<Mesa> get mesasFiltradas => List.unmodifiable(
    _filtroStatus == null
        ? _mesas
        : _mesas.where((mesa) => mesa.status == _filtroStatus),
  );

  int contarMesas(MesaStatus status) =>
      _mesas.where((mesa) => mesa.status == status).length;

  void alternarTema() {
    _themeMode = _themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    notifyListeners();
  }

  void alternarModoEdicaoMesas() {
    _modoEdicaoMesas = !_modoEdicaoMesas;
    notifyListeners();
  }

  String? alternarDisponibilidadeMesa(int mesaId) {
    if (_modoEdicaoMesas) {
      return 'Conclua a edição antes de alterar a disponibilidade.';
    }
    final mesa = _mesaPorId(mesaId);
    if (mesa == null) return 'Mesa não encontrada.';
    if (mesa.bloqueadaParaEdicaoDireta) {
      return 'Mesas reservadas ou em espera estão bloqueadas.';
    }

    mesa.status = mesa.status == MesaStatus.disponivel
        ? MesaStatus.ocupada
        : MesaStatus.disponivel;
    if (mesa.status == MesaStatus.disponivel) {
      mesa.clienteAtual = null;
    }
    if (_apiLoaded && _api.token != null) {
      unawaited(
        _api
            .atualizarMesa(
              restaurantId: _restaurantId,
              mesaId: mesaId,
              status: _statusApi(mesa.status),
            )
            .catchError((_) => <String, dynamic>{}),
      );
    }
    notifyListeners();
    return null;
  }

  String? adicionarMesa({required int numero, required int capacidade}) {
    if (!_modoEdicaoMesas) return 'Ative a edição das mesas primeiro.';
    if (numero < 1 || capacidade < 1) {
      return 'Número e capacidade devem ser maiores que zero.';
    }
    if (_mesas.any((mesa) => mesa.numero == numero)) {
      return 'Já existe uma mesa com esse número.';
    }

    _mesas.add(
      Mesa(id: _proximoIdMesa++, numero: numero, capacidade: capacidade),
    );
    if (_apiLoaded && _api.token != null) {
      unawaited(
        _api
            .criarMesa(
              restaurantId: _restaurantId,
              tableNumber: '$numero',
              capacidade: capacidade,
            )
            .catchError((_) => <String, dynamic>{}),
      );
    }
    notifyListeners();
    return null;
  }

  void definirFiltro(MesaStatus? status) {
    _filtroStatus = _filtroStatus == status ? null : status;
    notifyListeners();
  }

  String? adicionarEntrada({
    required String nome,
    required String telefone,
    required int pessoas,
    required String email,
    required String observacoes,
    required TipoEntrada tipo,
    int? mesaIdVinculada,
  }) {
    if (nome.trim().isEmpty || pessoas < 1) {
      return 'Informe o nome do cliente e pelo menos uma pessoa.';
    }

    if (tipo == TipoEntrada.filaEspera && mesaIdVinculada != null) {
      return 'Entradas da fila de espera não podem ter mesa vinculada.';
    }

    if (mesaIdVinculada != null) {
      final mesa = _mesaPorId(mesaIdVinculada);
      if (tipo != TipoEntrada.reserva ||
          mesa == null ||
          mesa.status != MesaStatus.disponivel) {
        return 'A mesa selecionada não está mais disponível.';
      }
      if (mesa.capacidade < pessoas) {
        return 'A mesa selecionada não comporta todas as pessoas.';
      }
    }

    final id = _proximoId++;
    final entrada = ClienteEntrada(
      id: id,
      nome: nome.trim(),
      telefone: telefone.trim(),
      pessoas: pessoas,
      email: email.trim(),
      observacoes: observacoes.trim(),
      tipo: tipo,
      mesaIdVinculada: mesaIdVinculada,
    );
    _entradas.add(entrada);

    if (mesaIdVinculada != null) {
      final mesa = _mesaPorId(mesaIdVinculada)!;
      mesa
        ..status = MesaStatus.reservada
        ..clienteAtual = entrada.nome;
    } else if (tipo == TipoEntrada.filaEspera &&
        _apiLoaded &&
        _api.token != null) {
      unawaited(
        _api
            .adicionarFila(
              restaurantId: _restaurantId,
              nome: nome,
              pessoas: pessoas,
              telefone: telefone,
              email: email,
            )
            .catchError((_) => <String, dynamic>{}),
      );
    }

    notifyListeners();
    return null;
  }

  void chamarEntrada(int entradaId) {
    final entrada = _entradaPorId(entradaId);
    if (entrada == null || entrada.chamado) return;
    entrada.chamado = true;
    notifyListeners();
  }

  String? atenderEntrada(int entradaId) {
    final entrada = _entradaPorId(entradaId);
    if (entrada == null) return 'Esta entrada não está mais ativa.';

    Mesa? mesa;
    if (entrada.mesaIdVinculada != null) {
      mesa = _mesaPorId(entrada.mesaIdVinculada!);
      if (mesa == null || mesa.status != MesaStatus.reservada) {
        return 'A mesa vinculada não está mais reservada para este cliente.';
      }
      if (mesa.capacidade < entrada.pessoas) {
        return 'A mesa vinculada não comporta todas as pessoas.';
      }
    } else {
      final candidatas =
          _mesas
              .where(
                (item) =>
                    item.status == MesaStatus.disponivel &&
                    item.capacidade >= entrada.pessoas,
              )
              .toList()
            ..sort((a, b) => a.capacidade.compareTo(b.capacidade));
      if (candidatas.isEmpty) {
        return 'Nenhuma mesa livre com capacidade adequada no momento.';
      }
      mesa = candidatas.first;
    }

    mesa
      ..status = MesaStatus.ocupada
      ..clienteAtual = entrada.nome;
    _entradas.remove(entrada);
    if (entrada.tipo == TipoEntrada.filaEspera &&
        _apiLoaded &&
        _api.token != null) {
      unawaited(
        _api
            .excluirFila(restaurantId: _restaurantId, entradaId: entrada.id)
            .catchError((_) {}),
      );
    }
    notifyListeners();
    return null;
  }

  void excluirEntrada(int entradaId) {
    final entrada = _entradaPorId(entradaId);
    if (entrada == null) return;

    if (entrada.mesaIdVinculada case final mesaId?) {
      final mesa = _mesaPorId(mesaId);
      if (mesa != null &&
          mesa.status == MesaStatus.reservada &&
          mesa.clienteAtual == entrada.nome) {
        mesa
          ..status = MesaStatus.disponivel
          ..clienteAtual = null;
      }
    }

    _entradas.remove(entrada);
    if (entrada.tipo == TipoEntrada.filaEspera &&
        _apiLoaded &&
        _api.token != null) {
      unawaited(
        _api
            .excluirFila(restaurantId: _restaurantId, entradaId: entrada.id)
            .catchError((_) {}),
      );
    }
    notifyListeners();
  }

  String? atualizarMesa({
    required int mesaId,
    required int numero,
    required int capacidade,
    required String observacao,
    required MesaStatus status,
  }) {
    if (!_modoEdicaoMesas) return 'Ative a edição das mesas primeiro.';
    final mesa = _mesaPorId(mesaId);
    if (mesa == null) return 'Mesa não encontrada.';
    if (mesa.bloqueadaParaEdicaoDireta) {
      return 'Mesas reservadas ou em espera não podem ser editadas diretamente.';
    }
    if (status != MesaStatus.disponivel && status != MesaStatus.ocupada) {
      return 'Na edição direta, o status deve ser Livre ou Ocupada.';
    }
    if (numero < 1 || capacidade < 1) {
      return 'Número e capacidade devem ser maiores que zero.';
    }
    if (_mesas.any((item) => item.id != mesaId && item.numero == numero)) {
      return 'Já existe uma mesa com esse número.';
    }

    mesa
      ..numero = numero
      ..capacidade = capacidade
      ..observacao = observacao.trim()
      ..status = status;
    if (status == MesaStatus.disponivel) {
      mesa.clienteAtual = null;
    }
    if (_apiLoaded && _api.token != null) {
      unawaited(
        _api
            .atualizarMesa(
              restaurantId: _restaurantId,
              mesaId: mesaId,
              tableNumber: '$numero',
              capacidade: capacidade,
              status: _statusApi(status),
            )
            .catchError((_) => <String, dynamic>{}),
      );
    }
    notifyListeners();
    return null;
  }

  String? excluirMesa(int mesaId) {
    if (!_modoEdicaoMesas) return 'Ative a edição das mesas primeiro.';
    final mesa = _mesaPorId(mesaId);
    if (mesa == null) return 'Mesa não encontrada.';
    if (mesa.bloqueadaParaEdicaoDireta) {
      return 'Mesas reservadas ou em espera não podem ser excluídas.';
    }

    _mesas.remove(mesa);
    if (_apiLoaded && _api.token != null) {
      unawaited(
        _api
            .excluirMesa(restaurantId: _restaurantId, mesaId: mesaId)
            .catchError((_) {}),
      );
    }
    notifyListeners();
    return null;
  }

  String? liberarMesa(int mesaId) {
    final mesa = _mesaPorId(mesaId);
    if (mesa == null) return 'Mesa não encontrada.';

    for (final entrada in _entradas) {
      if (entrada.mesaIdVinculada == mesaId) {
        entrada.mesaIdVinculada = null;
      }
    }
    mesa
      ..status = MesaStatus.disponivel
      ..clienteAtual = null;
    notifyListeners();
    return null;
  }

  Mesa? _mesaPorId(int id) {
    for (final mesa in _mesas) {
      if (mesa.id == id) return mesa;
    }
    return null;
  }

  ClienteEntrada? _entradaPorId(int id) {
    for (final entrada in _entradas) {
      if (entrada.id == id) return entrada;
    }
    return null;
  }
}
