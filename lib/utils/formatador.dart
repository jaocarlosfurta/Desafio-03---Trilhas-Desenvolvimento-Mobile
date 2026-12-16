String formatarReais(double valor) {
  final centavosTotais = (valor.abs() * 100).round();
  final reais = centavosTotais ~/ 100;
  final centavos = centavosTotais % 100;

  final texto =
      'R\$ ${_agruparMilhares(reais.toString())},'
      '${centavos.toString().padLeft(2, '0')}';

  return (valor < 0 && centavosTotais != 0) ? '-$texto' : texto;
}

String _agruparMilhares(String digitos) {
  final buffer = StringBuffer();
  for (var i = 0; i < digitos.length; i++) {
    final restantes = digitos.length - i;
    buffer.write(digitos[i]);
    if (restantes > 1 && restantes % 3 == 1) {
      buffer.write('.');
    }
  }
  return buffer.toString();
}
