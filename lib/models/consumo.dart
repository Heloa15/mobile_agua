class ConsumoAgua {
  String data;
  double quantidadeEmMl;
  double pesoAtualKg;

  ConsumoAgua({
    required this.data,
    required this.quantidadeEmMl,
    required this.pesoAtualKg,
  });

  double get metaDiaria {
    return pesoAtualKg * 35;
  }

  double get porcentagemMeta {
    if (metaDiaria == 0) {
      return 0;
    }

    return (quantidadeEmMl / metaDiaria) * 100;
  }
}
