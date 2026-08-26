import 'package:flutter/material.dart';
import '../models/consumo.dart';

class HomeScreen extends StatefulWidget {
  final bool temaEscuro;
  final ValueChanged<bool> onTemaChanged;

  const HomeScreen({
    super.key,
    required this.temaEscuro,
    required this.onTemaChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<ConsumoAgua> consumos = [];

  Future<void> adicionarConsumo() async {
    final resultado = await showDialog<ConsumoAgua>(
      context: context,
      builder: (context) {
        return const FormularioAgua();
      },
    );

    if (resultado != null) {
      setState(() {
        consumos.add(resultado);
      });
    }
  }

  Future<void> editarConsumo(int index) async {
    final resultado = await showDialog<ConsumoAgua>(
      context: context,
      builder: (context) {
        return FormularioAgua(consumo: consumos[index]);
      },
    );

    if (resultado != null) {
      setState(() {
        consumos[index] = resultado;
      });
    }
  }

  void excluirConsumo(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir registro'),
          content: const Text('Deseja realmente excluir este registro?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  consumos.removeAt(index);
                });

                Navigator.pop(context);
              },
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Consumo de Água',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(onPressed: adicionarConsumo, icon: const Icon(Icons.add)),
        ],
      ),
      body: consumos.isEmpty
          ? const Center(child: Text('Nenhum consumo registrado.'))
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: consumos.length,
              itemBuilder: (context, index) {
                final consumo = consumos[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    onTap: () {
                      editarConsumo(index);
                    },
                    leading: const CircleAvatar(child: Icon(Icons.water_drop)),
                    title: Text(
                      consumo.data,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 5),
                        Text(
                          'Quantidade: '
                          '${consumo.quantidadeEmMl.toStringAsFixed(0)} ml',
                        ),
                        Text(
                          'Peso: '
                          '${consumo.pesoAtualKg.toStringAsFixed(1)} kg',
                        ),
                        Text(
                          'Meta diária: '
                          '${consumo.metaDiaria.toStringAsFixed(0)} ml',
                        ),
                        Text(
                          'Meta atingida: '
                          '${consumo.porcentagemMeta.toStringAsFixed(1)}%',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      onPressed: () {
                        excluirConsumo(index);
                      },
                      icon: const Icon(Icons.delete),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: adicionarConsumo,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class FormularioAgua extends StatefulWidget {
  final ConsumoAgua? consumo;

  const FormularioAgua({super.key, this.consumo});

  @override
  State<FormularioAgua> createState() => _FormularioAguaState();
}

class _FormularioAguaState extends State<FormularioAgua> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController dataController;
  late TextEditingController quantidadeController;
  late TextEditingController pesoController;

  @override
  void initState() {
    super.initState();

    dataController = TextEditingController(text: widget.consumo?.data ?? '');

    quantidadeController = TextEditingController(
      text: widget.consumo?.quantidadeEmMl.toString() ?? '',
    );

    pesoController = TextEditingController(
      text: widget.consumo?.pesoAtualKg.toString() ?? '',
    );
  }

  @override
  void dispose() {
    dataController.dispose();
    quantidadeController.dispose();
    pesoController.dispose();

    super.dispose();
  }

  void salvar() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final quantidade = double.tryParse(
      quantidadeController.text.replaceAll(',', '.'),
    );

    final peso = double.tryParse(pesoController.text.replaceAll(',', '.'));

    if (quantidade == null || peso == null) {
      return;
    }

    final consumo = ConsumoAgua(
      data: dataController.text.trim(),
      quantidadeEmMl: quantidade,
      pesoAtualKg: peso,
    );

    Navigator.pop(context, consumo);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.consumo == null ? 'Novo consumo' : 'Editar consumo'),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: dataController,
                decoration: const InputDecoration(
                  labelText: 'Data',
                  hintText: 'Ex.: 19/08/2026',
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Informe a data';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: quantidadeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Quantidade',
                  hintText: 'Ex.: 2000',
                  suffixText: 'ml',
                  prefixIcon: Icon(Icons.water_drop),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Informe a quantidade';
                  }

                  final numero = double.tryParse(valor.replaceAll(',', '.'));

                  if (numero == null || numero <= 0) {
                    return 'Informe uma quantidade válida';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: pesoController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Peso atual',
                  hintText: 'Ex.: 70',
                  suffixText: 'kg',
                  prefixIcon: Icon(Icons.monitor_weight),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Informe o peso';
                  }

                  final numero = double.tryParse(valor.replaceAll(',', '.'));

                  if (numero == null || numero <= 0) {
                    return 'Informe um peso válido';
                  }

                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: salvar,
          child: Text(widget.consumo == null ? 'Salvar' : 'Alterar'),
        ),
      ],
    );
  }
}
