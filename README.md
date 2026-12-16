# Meu Gerenciador Financeiro

**Trilha:** Desenvolvimento Mobile — Desafio 3
**Integrantes:** João Carlos Furtado da Silva

## Descrição

Gerenciador financeiro que funciona no terminal, escrito em Dart. Permite
registrar receitas e despesas, consultar e filtrar as movimentações, remover
registros e acompanhar o saldo com um resumo dos gastos por categoria.
Os dados ficam apenas em memória enquanto o programa está em execução.

## Funcionalidades

- Menu interativo que continua aberto até o usuário escolher **Sair**
- Cadastro de receitas e despesas (identificador único, descrição, valor, tipo e categoria)
- Listagem de todas as movimentações
- Filtro por tipo (receita ou despesa) ou por categoria
- Remoção pelo identificador, com atualização automática dos totais
- Resumo financeiro (carregamento assíncrono): total de receitas, total de despesas,
  saldo (pode ser negativo) e gastos por categoria com percentual
- Opção extra para carregar **dados fictícios**.
- Valores exibidos em reais com duas casas decimais (ex.: `R$ 1.234,56`)

## Validações

- Valor precisa ser numérico, positivo e finito (`NaN`, `Infinity`, zero e negativos são recusados)
- Aceita `150`, `150.50`, `150,50` e `1.234,56`
- Descrição e categoria não podem ficar vazias
- A categoria é padronizada (`ALIMENTAÇÃO` e `alimentação` viram `Alimentação`)
- Opções inválidas e identificadores inexistentes mostram uma mensagem e o programa continua

## Como executar

Com o Dart SDK instalado, dentro da pasta do projeto:

```
dart run
```

Para rodar as verificações automáticas:

```
dart run test/verificacoes.dart
```

## Uso de IA

Foi usada a IA **Claude** (Anthropic) para formatação e correção ortografica do ```readme.md```.
