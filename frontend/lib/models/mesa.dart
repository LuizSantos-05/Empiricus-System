enum MesaStatus { disponivel, ocupada, reservada, emEspera }

class Mesa {
  Mesa({
    required this.id,
    required this.numero,
    required this.capacidade,
    this.status = MesaStatus.disponivel,
    this.clienteAtual,
    this.observacao = '',
  });

  final int id;
  int numero;
  int capacidade;
  MesaStatus status;
  String? clienteAtual;
  String observacao;

  bool get bloqueadaParaEdicaoDireta =>
      status == MesaStatus.reservada || status == MesaStatus.emEspera;
}
