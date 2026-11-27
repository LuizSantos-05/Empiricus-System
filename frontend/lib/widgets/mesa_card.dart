import 'package:flutter/material.dart';

import '../models/mesa.dart';

class MesaCard extends StatelessWidget {
  const MesaCard({
    required this.mesa,
    required this.modoEdicao,
    required this.onTap,
    this.onExcluir,
    super.key,
  });

  final Mesa mesa;
  final bool modoEdicao;
  final VoidCallback? onTap;
  final VoidCallback? onExcluir;

  @override
  Widget build(BuildContext context) {
    final cor = switch (mesa.status) {
      MesaStatus.disponivel => const Color(0xFF4ADE80),
      MesaStatus.ocupada => const Color(0xFFF87171),
      MesaStatus.reservada => const Color(0xFF60A5FA),
      MesaStatus.emEspera => const Color(0xFFFBBF24),
    };
    final status = switch (mesa.status) {
      MesaStatus.disponivel => 'DISPONÍVEL',
      MesaStatus.ocupada => 'OCUPADA',
      MesaStatus.reservada => 'RESERVADA',
      MesaStatus.emEspera => 'EM ESPERA',
    };
    final theme = Theme.of(context);
    final bloqueadaNoModoEdicao = modoEdicao && mesa.bloqueadaParaEdicaoDireta;

    final card = Material(
      color: cor.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: bloqueadaNoModoEdicao ? null : onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: cor,
              width: mesa.status == MesaStatus.disponivel ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Mesa ${mesa.numero}',
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  if (mesa.bloqueadaParaEdicaoDireta)
                    Icon(Icons.lock_outline, color: cor, size: 16)
                  else if (modoEdicao)
                    Icon(Icons.edit_outlined, color: cor, size: 16),
                  if (modoEdicao && !mesa.bloqueadaParaEdicaoDireta)
                    IconButton(
                      tooltip: 'Excluir mesa ${mesa.numero}',
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      onPressed: onExcluir,
                      icon: const Icon(Icons.delete_outline, size: 18),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${mesa.capacidade} lugares',
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
              const Spacer(),
              Text(
                mesa.clienteAtual ?? status,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: cor,
                  fontSize: 10,
                  letterSpacing: 0.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!bloqueadaNoModoEdicao) return card;

    return Tooltip(
      message: 'Mesas reservadas ou em espera não podem ser editadas.',
      child: card,
    );
  }
}
