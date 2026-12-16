import '../models/movimentacao.dart';
import '../utils/validador.dart';

class ResumoFinanceiro {
  final double totalReceitas;
  final double totalDespesas;
  final double saldo;
  final Map<String, double> gastosPorCategoria;

  ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.saldo,
    required this.gastosPorCategoria,
  });
}

class GerenciadorFinanceiro {
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  List<Movimentacao> get movimentacoes => List.unmodifiable(_movimentacoes);

  String normalizarCategoria(String categoria) {
    final limpa = validarTextoNaoVazio(categoria, 'categoria');
    return limpa[0].toUpperCase() + limpa.substring(1).toLowerCase();
  }

  Movimentacao cadastrar({
    required TipoMovimentacao tipo,
    required String descricao,
    required double valor,
    required String categoria,
  }) {
    final descricaoLimpa = validarTextoNaoVazio(descricao, 'descrição');
    final categoriaLimpa = normalizarCategoria(categoria);
    final valorValido = validarValor(valor);

    final movimentacao = Movimentacao(
      id: _proximoId++,
      descricao: descricaoLimpa,
      valor: (valorValido * 100).round() / 100,
      tipo: tipo,
      categoria: categoriaLimpa,
    );
    _movimentacoes.add(movimentacao);
    return movimentacao;
  }

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) {
    return _movimentacoes.where((m) => m.tipo == tipo).toList();
  }

  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final alvo = normalizarCategoria(categoria);
    return _movimentacoes.where((m) => m.categoria == alvo).toList();
  }

  Movimentacao remover(int id) {
    final indice = _movimentacoes.indexWhere((m) => m.id == id);
    if (indice == -1) {
      throw ErroValidacao('Não existe movimentação com o identificador $id.');
    }
    return _movimentacoes.removeAt(indice);
  }

  double get totalReceitas => _somar(TipoMovimentacao.receita);

  double get totalDespesas => _somar(TipoMovimentacao.despesa);

  double get saldo => totalReceitas - totalDespesas;

  double _somar(TipoMovimentacao tipo) {
    return _movimentacoes
        .where((m) => m.tipo == tipo)
        .fold(0.0, (soma, m) => soma + m.valor);
  }

  Map<String, double> gastosPorCategoria() {
    final gastos = <String, double>{};
    for (final m in _movimentacoes) {
      if (m.tipo == TipoMovimentacao.despesa) {
        gastos[m.categoria] = (gastos[m.categoria] ?? 0) + m.valor;
      }
    }
    return gastos;
  }

  Future<ResumoFinanceiro> gerarResumo({
    Duration atraso = const Duration(seconds: 2),
  }) async {
    await Future.delayed(atraso);
    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      saldo: saldo,
      gastosPorCategoria: gastosPorCategoria(),
    );
  }

  void carregarDadosFicticios() {
    cadastrar(
      tipo: TipoMovimentacao.receita,
      descricao: 'Salário',
      valor: 3500,
      categoria: 'Trabalho',
    );
    cadastrar(
      tipo: TipoMovimentacao.receita,
      descricao: 'Venda de projeto freelancer',
      valor: 800,
      categoria: 'Extra',
    );
    cadastrar(
      tipo: TipoMovimentacao.despesa,
      descricao: 'Aluguel',
      valor: 1200,
      categoria: 'Moradia',
    );
    cadastrar(
      tipo: TipoMovimentacao.despesa,
      descricao: 'Supermercado',
      valor: 450.75,
      categoria: 'Alimentação',
    );
    cadastrar(
      tipo: TipoMovimentacao.despesa,
      descricao: 'Pizza com amigos',
      valor: 89.9,
      categoria: 'Alimentação',
    );
    cadastrar(
      tipo: TipoMovimentacao.despesa,
      descricao: 'Internet',
      valor: 99.9,
      categoria: 'Moradia',
    );
    cadastrar(
      tipo: TipoMovimentacao.despesa,
      descricao: 'Ônibus',
      valor: 120,
      categoria: 'Transporte',
    );
  }
}
