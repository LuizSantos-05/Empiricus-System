import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:empiricus_system/config/app_version.dart';
import 'package:empiricus_system/main.dart';

void main() {
  testWidgets('abre o login com a versão atual', (tester) async {
    await tester.pumpWidget(const EmpiricusApp());

    expect(find.text('EMPIRICUS SYSTEM'), findsOneWidget);
    expect(find.text(AppVersion.version), findsOneWidget);
    expect(find.text('ENTRAR'), findsOneWidget);
  });

  testWidgets('login navega para o painel com listas distintas', (
    tester,
  ) async {
    await tester.pumpWidget(const EmpiricusApp());
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'teste@empiricus.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'senha123');
    await tester.tap(find.text('ENTRAR'));
    await tester.pumpAndSettle();

    expect(find.text('MAPA DE MESAS'), findsOneWidget);
    expect(find.text('Fila de espera'), findsOneWidget);
    expect(find.text('Reservas'), findsOneWidget);
  });

  testWidgets('tema alterna globalmente no login e no painel', (tester) async {
    await tester.pumpWidget(const EmpiricusApp());
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.tap(find.byTooltip('Ativar modo claro'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'teste@empiricus.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'senha123');
    await tester.tap(find.text('ENTRAR'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ativar modo escuro'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('botão + adiciona mesa e edição permite excluí-la', (
    tester,
  ) async {
    await tester.pumpWidget(const EmpiricusApp());
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'teste@empiricus.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'senha123');
    await tester.tap(find.text('ENTRAR'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Adicionar mesa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ADICIONAR'));
    await tester.pumpAndSettle();
    expect(find.text('Mesa 11'), findsOneWidget);

    await tester.tap(find.text('Edição'));
    await tester.pumpAndSettle();
    expect(find.text('Concluir'), findsOneWidget);

    final botaoExcluir = find.byTooltip('Excluir mesa 11');
    await tester.ensureVisible(botaoExcluir);
    await tester.pumpAndSettle();
    await tester.tap(botaoExcluir);
    await tester.pumpAndSettle();
    await tester.tap(find.text('EXCLUIR').last);
    await tester.pumpAndSettle();
    expect(find.text('Mesa 11'), findsNothing);
  });

  testWidgets('modo de edição permite alterar uma mesa', (tester) async {
    await tester.pumpWidget(const EmpiricusApp());
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'teste@empiricus.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'senha123');
    await tester.tap(find.text('ENTRAR'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edição'));
    await tester.pumpAndSettle();
    final mesa = find.text('Mesa 1');
    await tester.ensureVisible(mesa);
    await tester.tap(mesa);
    await tester.pumpAndSettle();

    final camposDialogo = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(camposDialogo.at(0), '20');
    await tester.enterText(camposDialogo.at(1), '5');
    await tester.tap(find.text('SALVAR'));
    await tester.pumpAndSettle();

    expect(find.text('Mesa 20'), findsOneWidget);
    expect(find.text('5 lugares'), findsOneWidget);
  });
}
