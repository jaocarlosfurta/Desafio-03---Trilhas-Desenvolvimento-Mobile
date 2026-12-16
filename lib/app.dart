import 'dart:io';

import 'models/movimentacao.dart';
import 'services/gerenciador_financeiro.dart';
import 'utils/formatador.dart';
import 'utils/validador.dart';

class EntradaEncerrada implements Exception {}

class AplicativoTerminal {
  final GerenciadorFinanceiro _gerenciador;

  AplicativoTerminal([GerenciadorFinanceiro? gerenciador])
    : _gerenciador = gerenciador ?? GerenciadorFinanceiro();

  Future<void> executar() async {
    _mostrarBoasVindas();

    var executando = true;
    while (executando) {
      _mostrarMenu();
      try {
        final opcao = _ler('Escolha uma opção: ').trim();
        switch (opcao) {
          case '1':
            _cadastrar();
          case '2':
            _consultar();
          case '3':
            _filtrar();
          case '4':
            _remover();
          case '5':
            await _mostrarResumo();
          case '6':
            _carregarDadosFicticios();
          case '0':
            executando = false;
          default:
            print('\n[!] Opção inválida. Digite um número do menu.');
        }
      } on ErroValidacao catch (e) {
        print('\n[!] ${e.mensagem}');
      } on EntradaEncerrada {
        print('\nEntrada encerrada.');
        executando = false;
      } catch (e) {
        print('\n[!] Ocorreu um erro inesperado: $e');
      }
    }

    print('\nObrigado por usar o Meu Gerenciador Financeiro. Até logo!');
  }

  void _mostrarBoasVindas() {
    print('==============================================');
    print('         MEU GERENCIADOR FINANCEIRO');
    print('==============================================');
    print('Bem-vindo! Controle suas receitas e despesas');
    print('direto do terminal.');
  }

  void _mostrarMenu() {
    print('\n------------------- MENU ---------------------');
    print(' 1 - Cadastrar movimentação');
    print(' 2 - Consultar movimentações');
    print(' 3 - Filtrar movimentações');
    print(' 4 - Remover movimentação');
    print(' 5 - Resumo financeiro');
    print(' 6 - Carregar dados fictícios (para testes)');
    print(' 0 - Sair');
    print('----------------------------------------------');
  }

  void _cadastrar() {
    print('\n--- Nova movimentação ---');
    final tipo = _lerValidado('Tipo (1 = Receita, 2 = Despesa): ', (texto) {
      switch (texto.trim()) {
        case '1':
          return TipoMovimentacao.receita;
        case '2':
          return TipoMovimentacao.despesa;
        default:
          throw ErroValidacao('Tipo inválido. Digite 1 ou 2.');
      }
    });
    final descricao = _lerValidado(
      'Descrição: ',
      (texto) => validarTextoNaoVazio(texto, 'descrição'),
    );
    final valor = _lerValidado('Valor (ex.: 150,50): ', converterValor);
    final categoria = _lerValidado(
      'Categoria: ',
      (texto) => _gerenciador.normalizarCategoria(texto),
    );

    final m = _gerenciador.cadastrar(
      tipo: tipo,
      descricao: descricao,
      valor: valor,
      categoria: categoria,
    );
    print(
      '\nMovimentação #${m.id} cadastrada: ${m.tipo.rotulo} de '
      '${formatarReais(m.valor)} em "${m.categoria}".',
    );
  }

  void _consultar() {
    print('\n--- Todas as movimentações ---');
    _imprimirTabela(_gerenciador.movimentacoes);
  }

  void _filtrar() {
    print('\n--- Filtrar movimentações ---');
    print(' 1 - Por tipo (receita ou despesa)');
    print(' 2 - Por categoria');
    final opcao = _ler('Escolha: ').trim();

    switch (opcao) {
      case '1':
        final tipo = _lerValidado('Tipo (1 = Receita, 2 = Despesa): ', (texto) {
          switch (texto.trim()) {
            case '1':
              return TipoMovimentacao.receita;
            case '2':
              return TipoMovimentacao.despesa;
            default:
              throw ErroValidacao('Tipo inválido. Digite 1 ou 2.');
          }
        });
        print('\n--- ${tipo.rotulo}s ---');
        _imprimirTabela(_gerenciador.filtrarPorTipo(tipo));
      case '2':
        final categoria = _lerValidado(
          'Categoria: ',
          (texto) => _gerenciador.normalizarCategoria(texto),
        );
        print('\n--- Categoria "$categoria" ---');
        _imprimirTabela(_gerenciador.filtrarPorCategoria(categoria));
      default:
        throw ErroValidacao('Opção de filtro inválida.');
    }
  }

  void _remover() {
    print('\n--- Remover movimentação ---');
    if (_gerenciador.movimentacoes.isEmpty) {
      print('Não há movimentações para remover.');
      return;
    }
    _imprimirTabela(_gerenciador.movimentacoes);
    final id = converterId(_ler('\nIdentificador a remover: '));
    final removida = _gerenciador.remover(id);
    print(
      '\nMovimentação #${removida.id} ("${removida.descricao}") '
      'removida. Os totais foram atualizados.',
    );
  }

  Future<void> _mostrarResumo() async {
    print('\nCarregando resumo financeiro...');
    final resumo = await _gerenciador.gerarResumo();

    print('\n============ RESUMO FINANCEIRO ============');
    print('Total de receitas: ${formatarReais(resumo.totalReceitas)}');
    print('Total de despesas: ${formatarReais(resumo.totalDespesas)}');
    print('Saldo:             ${formatarReais(resumo.saldo)}');
    print('-------------------------------------------');
    print('Gastos por categoria:');
    if (resumo.gastosPorCategoria.isEmpty) {
      print('  (nenhuma despesa registrada)');
    } else {
      final largura = resumo.gastosPorCategoria.keys.fold<int>(
        0,
        (maior, c) => c.length > maior ? c.length : maior,
      );
      resumo.gastosPorCategoria.forEach((categoria, total) {
        final percentual = total / resumo.totalDespesas * 100;
        print(
          '  ${categoria.padRight(largura)}  '
          '${formatarReais(total).padLeft(14)}  '
          '(${percentual.toStringAsFixed(1)}%)',
        );
      });
    }
    print('===========================================');
  }

  void _carregarDadosFicticios() {
    _gerenciador.carregarDadosFicticios();
    print('\nDados fictícios carregados. Use a opção 2 para vê-los.');
  }

  String _ler(String pergunta) {
    stdout.write(pergunta);
    final linha = stdin.readLineSync();
    if (linha == null) {
      throw EntradaEncerrada();
    }
    return linha;
  }

  T _lerValidado<T>(String pergunta, T Function(String) converter) {
    while (true) {
      final texto = _ler(pergunta);
      try {
        return converter(texto);
      } on ErroValidacao catch (e) {
        print('  [!] ${e.mensagem} Tente novamente.');
      }
    }
  }

  void _imprimirTabela(List<Movimentacao> lista) {
    if (lista.isEmpty) {
      print('Nenhuma movimentação encontrada.');
      return;
    }

    const cabecalho = ['ID', 'Tipo', 'Descrição', 'Categoria', 'Valor'];
    final linhas = lista
        .map(
          (m) => [
            m.id.toString(),
            m.tipo.rotulo,
            m.descricao,
            m.categoria,
            formatarReais(m.valor),
          ],
        )
        .toList();

    final larguras = List<int>.generate(cabecalho.length, (i) {
      return linhas.fold<int>(
        cabecalho[i].length,
        (maior, l) => l[i].length > maior ? l[i].length : maior,
      );
    });

    String montar(List<String> colunas) {
      final partes = <String>[];
      for (var i = 0; i < colunas.length; i++) {
        partes.add(
          i == colunas.length - 1
              ? colunas[i].padLeft(larguras[i])
              : colunas[i].padRight(larguras[i]),
        );
      }
      return partes.join(' | ');
    }

    final cab = montar(cabecalho);
    print(cab);
    print('-' * cab.length);
    for (final linha in linhas) {
      print(montar(linha));
    }
    print('\n${lista.length} registro(s).');
  }
}
