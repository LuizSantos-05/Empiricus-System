import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:empiricus_system/controllers/sistema_controller.dart';
import 'package:empiricus_system/models/cliente_entrada.dart';
import 'package:empiricus_system/models/mesa.dart';

void main() {
  late SistemaController controller;

  setUp(() {
    controller = SistemaController();
  });

  tearDown(() {
    controller.dispose();
  });

  test('tema inicia escuro e alterna para claro', () {
    expect(controller.themeMode, ThemeMode.dark);

    controller.alternarTema();

    expect(controller.themeMode, ThemeMode.light);
  });

  test(
    'fora da edição alterna disponibilidade e bloqueia mesas reservadas',
    () {
      expect(controller.alternarDisponibilidadeMesa(1), isNull);
      expect(controller.mesas.first.status, MesaStatus.ocupada);

      expect(controller.alternarDisponibilidadeMesa(4), contains('bloqueadas'));
      expect(
        controller.mesas.firstWhere((mesa) => mesa.id == 4).status,
        MesaStatus.reservada,
      );
    },
  );

  test('reserva vinculada bloqueia mesa e atender ocupa a mesma mesa', () {
    final erro = controller.adicionarEntrada(
      nome: 'Cliente teste',
      telefone: '',
      pessoas: 3,
      email: '',
      observacoes: '',
      tipo: TipoEntrada.reserva,
      mesaIdVinculada: 1,
    );

    expect(erro, isNull);
    expect(controller.mesas.first.status, MesaStatus.reservada);
    expect(controller.mesas.first.clienteAtual, 'Cliente teste');

    final entrada = controller.reservas.last;
    expect(controller.atenderEntrada(entrada.id), isNull);
    expect(controller.mesas.first.status, MesaStatus.ocupada);
    expect(controller.mesas.first.clienteAtual, 'Cliente teste');
    expect(controller.reservas.any((item) => item.id == entrada.id), isFalse);
  });

  test(
    'reserva sem mesa recebe a menor mesa livre com capacidade adequada',
    () {
      controller.adicionarEntrada(
        nome: 'Reserva aberta',
        telefone: '',
        pessoas: 3,
        email: '',
        observacoes: '',
        tipo: TipoEntrada.reserva,
      );
      final entrada = controller.reservas.last;

      expect(controller.atenderEntrada(entrada.id), isNull);
      expect(controller.mesas.first.status, MesaStatus.ocupada);
      expect(controller.mesas.first.clienteAtual, 'Reserva aberta');
    },
  );

  test('não atende entrada sem mesa livre de capacidade adequada', () {
    controller.adicionarEntrada(
      nome: 'Grupo grande',
      telefone: '',
      pessoas: 7,
      email: '',
      observacoes: '',
      tipo: TipoEntrada.filaEspera,
    );
    final entrada = controller.filaDeEspera.last;

    expect(
      controller.atenderEntrada(entrada.id),
      contains('capacidade adequada'),
    );
    expect(
      controller.filaDeEspera.any((item) => item.id == entrada.id),
      isTrue,
    );
  });

  test('edita dados e status permitido de mesa livre', () {
    controller.alternarModoEdicaoMesas();
    final erro = controller.atualizarMesa(
      mesaId: 1,
      numero: 11,
      capacidade: 5,
      observacao: 'Perto da janela',
      status: MesaStatus.ocupada,
    );
    final mesa = controller.mesas.firstWhere((item) => item.id == 1);

    expect(erro, isNull);
    expect(mesa.numero, 11);
    expect(mesa.capacidade, 5);
    expect(mesa.observacao, 'Perto da janela');
    expect(mesa.status, MesaStatus.ocupada);
  });

  test('bloqueia edição manual em mesas reservadas ou em espera', () {
    controller.alternarModoEdicaoMesas();
    for (final mesaId in [4, 10]) {
      final erro = controller.atualizarMesa(
        mesaId: mesaId,
        numero: 20,
        capacidade: 4,
        observacao: 'Alteração',
        status: MesaStatus.ocupada,
      );

      expect(erro, contains('não podem ser editadas'));
    }

    final erroStatus = controller.atualizarMesa(
      mesaId: 1,
      numero: 1,
      capacidade: 4,
      observacao: '',
      status: MesaStatus.reservada,
    );
    expect(erroStatus, contains('Livre ou Ocupada'));
  });

  test('adiciona e exclui mesa durante o modo de edição', () {
    controller.alternarModoEdicaoMesas();

    expect(controller.adicionarMesa(numero: 11, capacidade: 4), isNull);
    expect(controller.mesas.length, 11);

    final novaMesa = controller.mesas.last;
    expect(controller.excluirMesa(novaMesa.id), isNull);
    expect(controller.mesas.length, 10);
  });

  test('excluir reserva com mesa vinculada libera a mesa', () {
    controller.excluirEntrada(47);

    final mesa = controller.mesas.firstWhere((item) => item.id == 4);
    expect(mesa.status, MesaStatus.disponivel);
    expect(mesa.clienteAtual, isNull);
    expect(controller.reservas.any((entrada) => entrada.id == 47), isFalse);
  });
}
