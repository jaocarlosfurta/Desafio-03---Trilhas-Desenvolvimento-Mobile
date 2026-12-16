const double valorMaximo = 1000000000000;

class ErroValidacao implements Exception {
  final String mensagem;

  ErroValidacao(this.mensagem);

  @override
  String toString() => mensagem;
}

String validarTextoNaoVazio(String texto, String campo) {
  final limpo = texto.trim();
  if (limpo.isEmpty) {
    throw ErroValidacao('O campo $campo não pode ficar vazio.');
  }
  return limpo;
}

double validarValor(double valor) {
  if (valor.isNaN || valor.isInfinite) {
    throw ErroValidacao('O valor deve ser um número finito.');
  }
  if (valor <= 0) {
    throw ErroValidacao('O valor deve ser maior que zero.');
  }
  if (valor > valorMaximo) {
    throw ErroValidacao('O valor informado é alto demais.');
  }
  return valor;
}

double converterValor(String texto) {
  var limpo = texto.trim();
  if (limpo.isEmpty) {
    throw ErroValidacao('Informe um valor.');
  }
  if (limpo.contains(',')) {
    limpo = limpo.replaceAll('.', '').replaceAll(',', '.');
  }
  final valor = double.tryParse(limpo);
  if (valor == null) {
    throw ErroValidacao('"$texto" não é um valor numérico.');
  }
  return validarValor(valor);
}

int converterId(String texto) {
  final id = int.tryParse(texto.trim());
  if (id == null) {
    throw ErroValidacao('"$texto" não é um identificador válido.');
  }
  return id;
}
