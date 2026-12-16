import 'package:gerenciador_financeiro/models/movimentacao.dart';
import 'package:gerenciador_financeiro/services/gerenciador_financeiro.dart';
import 'package:gerenciador_financeiro/utils/formatador.dart';
import 'package:gerenciador_financeiro/utils/validador.dart';

var _falhas = 0;

void verificar(String nome, bool condicao) {
  print('${condicao ? "OK    " : "FALHOU"}  $nome');
  if (!condicao) _falhas++;
}

bool lancaErro(void Function() acao) {
  try {
    acao();
    return false;
  } on ErroValidacao {
    return true;
  }
}

Future<void> main() async {
  final g = GerenciadorFinanceiro();
  g.cadastrar(
    tipo: TipoMovimentacao.receita,
    descricao: 'Salário',
    valor: 2000,
    categoria: 'trabalho',
  );
  g.cadastrar(
    tipo: TipoMovimentacao.despesa,
    descricao: 'Mercado',
    valor: 300.5,
    categoria: 'ALIMENTAÇÃO',
  );
  g.cadastrar(
    tipo: TipoMovimentacao.despesa,
    descricao: 'Pizza',
    valor: 99.5,
    categoria: 'alimentação ',
  );
  g.cadastrar(
    tipo: TipoMovimentacao.despesa,
    descricao: 'Ônibus',
    valor: 50,
    categoria: 'Transporte',
  );

  verificar(
    'ids únicos e sequenciais',
    g.movimentacoes.map((m) => m.id).join(',') == '1,2,3,4',
  );
  verificar('total de receitas', g.totalReceitas == 2000);
  verificar('total de despesas', g.totalDespesas == 450);
  verificar('saldo', g.saldo == 1550);
  verificar(
    'categorias agrupadas sem diferenciar maiúsculas',
    g.gastosPorCategoria().length == 2 &&
        g.gastosPorCategoria()['Alimentação'] == 400,
  );
  verificar(
    'filtro por tipo despesa',
    g.filtrarPorTipo(TipoMovimentacao.despesa).length == 3,
  );
  verificar(
    'filtro por tipo receita',
    g.filtrarPorTipo(TipoMovimentacao.receita).length == 1,
  );
  verificar(
    'filtro por categoria',
    g.filtrarPorCategoria('transporte').length == 1,
  );

  g.remover(2);
  verificar('remoção atualiza despesas', g.totalDespesas == 149.5);
  verificar(
    'remoção atualiza gastos por categoria',
    g.gastosPorCategoria()['Alimentação'] == 99.5,
  );
  verificar(
    'remover id inexistente lança erro',
    lancaErro(() => g.remover(99)),
  );

  verificar('valor zero rejeitado', lancaErro(() => converterValor('0')));
  verificar('valor negativo rejeitado', lancaErro(() => converterValor('-10')));
  verificar('texto rejeitado', lancaErro(() => converterValor('abc')));
  verificar('NaN rejeitado', lancaErro(() => converterValor('NaN')));
  verificar('Infinity rejeitado', lancaErro(() => converterValor('Infinity')));
  verificar('valor vazio rejeitado', lancaErro(() => converterValor('  ')));
  verificar('vírgula aceita', converterValor('10,5') == 10.5);
  verificar('formato brasileiro aceito', converterValor('1.234,56') == 1234.56);
  verificar(
    'descrição vazia rejeitada',
    lancaErro(() {
      g.cadastrar(
        tipo: TipoMovimentacao.despesa,
        descricao: '   ',
        valor: 10,
        categoria: 'X',
      );
    }),
  );
  verificar(
    'categoria vazia rejeitada',
    lancaErro(() {
      g.cadastrar(
        tipo: TipoMovimentacao.despesa,
        descricao: 'Algo',
        valor: 10,
        categoria: '',
      );
    }),
  );
  verificar('id não numérico rejeitado', lancaErro(() => converterId('x')));

  verificar('formatação simples', formatarReais(5) == 'R\$ 5,00');
  verificar(
    'formatação com milhar',
    formatarReais(1234567.8) == 'R\$ 1.234.567,80',
  );
  verificar('formatação negativa', formatarReais(-50) == '-R\$ 50,00');

  final vazio = GerenciadorFinanceiro();
  final resumo = await vazio.gerarResumo(atraso: Duration.zero);
  verificar(
    'resumo vazio',
    resumo.saldo == 0 && resumo.gastosPorCategoria.isEmpty,
  );
  vazio.cadastrar(
    tipo: TipoMovimentacao.despesa,
    descricao: 'Conta',
    valor: 80,
    categoria: 'Casa',
  );
  verificar('saldo pode ser negativo', vazio.saldo == -80);

  print(
    _falhas == 0 ? '\nTodas as verificações passaram.' : '\n$_falhas falha(s).',
  );
  if (_falhas > 0) throw StateError('Há verificações com falha.');
}
