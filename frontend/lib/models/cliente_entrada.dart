enum TipoEntrada { filaEspera, reserva }

class ClienteEntrada {
  ClienteEntrada({
    required this.id,
    required this.nome,
    required this.telefone,
    required this.pessoas,
    required this.email,
    required this.observacoes,
    required this.tipo,
    this.mesaIdVinculada,
    this.chamado = false,
  });

  final int id;
  final String nome;
  final String telefone;
  final int pessoas;
  final String email;
  final String observacoes;
  final TipoEntrada tipo;
  int? mesaIdVinculada;
  bool chamado;
}
