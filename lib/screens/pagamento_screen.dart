import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/coquette_widgets.dart';

enum MetodoPagamento { pix, cartao }

class PagamentoScreen extends StatefulWidget {
  final String pedidoId;
  final double total;
  final List itens;

  const PagamentoScreen({
    super.key,
    required this.pedidoId,
    required this.total,
    required this.itens,
  });

  @override
  State<PagamentoScreen> createState() => _PagamentoScreenState();
}

class _PagamentoScreenState extends State<PagamentoScreen> {
  final formKey = GlobalKey<FormState>();
  final nomeController = TextEditingController();
  final numeroController = TextEditingController();
  final validadeController = TextEditingController();
  final cvvController = TextEditingController();

  MetodoPagamento metodoSelecionado = MetodoPagamento.pix;
  bool salvando = false;

  @override
  void dispose() {
    nomeController.dispose();
    numeroController.dispose();
    validadeController.dispose();
    cvvController.dispose();
    super.dispose();
  }

  Future<void> confirmarPagamento() async {
    if (metodoSelecionado == MetodoPagamento.cartao &&
        !(formKey.currentState?.validate() ?? false)) {
      return;
    }

    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return;
    }

    setState(() {
      salvando = true;
    });

    try {
      final pagamentoDados = metodoSelecionado == MetodoPagamento.pix
          ? {'tipo': 'Pix', 'chave': 'pix-app-compras-${widget.pedidoId}'}
          : {
              'tipo': 'Cartao',
              'nome': nomeController.text.trim(),
              'finalCartao': numeroController.text.trim().length >= 4
                  ? numeroController.text.trim().substring(
                      numeroController.text.trim().length - 4,
                    )
                  : numeroController.text.trim(),
              'validade': validadeController.text.trim(),
            };

      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(usuario.uid)
          .collection('pedidos')
          .doc(widget.pedidoId)
          .update({
            'status': 'pedido feito',
            'pagamentoStatus': 'aprovado',
            'metodoPagamento': metodoSelecionado == MetodoPagamento.pix
                ? 'Pix'
                : 'Cartao',
            'pagamentoDados': pagamentoDados,
            'dataPagamento': FieldValue.serverTimestamp(),
          });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pagamento confirmado com sucesso!')),
      );

      Navigator.pop(context);
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nao foi possivel confirmar o pagamento.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          salvando = false;
        });
      }
    }
  }

  String? validarCampoObrigatorio(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Preencha este campo';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final quantidadeTotal = widget.itens.fold<int>(0, (total, item) {
      if (item is Map && item['quantidade'] is num) {
        return total + (item['quantidade'] as num).toInt();
      }

      return total + 1;
    });

    return CoquetteScaffold(
      title: 'Pagamento',
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CoquetteCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                height: 44,
                                width: 44,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFE1EC),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.local_shipping_outlined,
                                  color: Color(0xFFFF5C98),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Resumo do pedido',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17,
                                      ),
                                    ),
                                    Text(
                                      '$quantidadeTotal unidade(s) no pedido',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total a pagar',
                                style: TextStyle(color: Colors.grey),
                              ),
                              Text(
                                'R\$ ${widget.total.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Color(0xFFFF5C98),
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Forma de pagamento',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _OpcaoPagamento(
                      titulo: 'Pix',
                      subtitulo: 'Confirmacao rapida com chave Pix do pedido',
                      icone: Icons.qr_code_2,
                      selecionado: metodoSelecionado == MetodoPagamento.pix,
                      onTap: () {
                        setState(() {
                          metodoSelecionado = MetodoPagamento.pix;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    _OpcaoPagamento(
                      titulo: 'Cartao de credito',
                      subtitulo: 'Cadastre o cartao para finalizar o pedido',
                      icone: Icons.credit_card,
                      selecionado: metodoSelecionado == MetodoPagamento.cartao,
                      onTap: () {
                        setState(() {
                          metodoSelecionado = MetodoPagamento.cartao;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: metodoSelecionado == MetodoPagamento.pix
                          ? _PixResumo(pedidoId: widget.pedidoId)
                          : _FormularioCartao(
                              formKey: formKey,
                              nomeController: nomeController,
                              numeroController: numeroController,
                              validadeController: validadeController,
                              cvvController: cvvController,
                              validarCampoObrigatorio: validarCampoObrigatorio,
                            ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFFFD3E2))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(color: Colors.grey),
                        ),
                        Text(
                          'R\$ ${widget.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Color(0xFFFF5C98),
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: salvando ? null : confirmarPagamento,
                      child: Text(
                        salvando ? 'Confirmando...' : 'Confirmar pagamento',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpcaoPagamento extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final IconData icone;
  final bool selecionado;
  final VoidCallback onTap;

  const _OpcaoPagamento({
    required this.titulo,
    required this.subtitulo,
    required this.icone,
    required this.selecionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selecionado
                ? const Color(0xFFFF7AAE)
                : const Color(0xFFFFD3E2),
            width: selecionado ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE1EC),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icone, color: const Color(0xFFFF5C98)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitulo,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(
              selecionado
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selecionado
                  ? const Color(0xFFFF5C98)
                  : const Color(0xFFB9A7AF),
            ),
          ],
        ),
      ),
    );
  }
}

class _PixResumo extends StatelessWidget {
  final String pedidoId;

  const _PixResumo({required this.pedidoId});

  @override
  Widget build(BuildContext context) {
    final chavePix = 'pix-app-compras-$pedidoId';

    return Container(
      key: const ValueKey('pix'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFD3E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pix do pedido',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          SelectableText(
            chavePix,
            style: const TextStyle(
              color: Color(0xFFFF5C98),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: chavePix));

              if (!context.mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Chave Pix copiada.')),
              );
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copiar chave Pix'),
          ),
        ],
      ),
    );
  }
}

class _FormularioCartao extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nomeController;
  final TextEditingController numeroController;
  final TextEditingController validadeController;
  final TextEditingController cvvController;
  final String? Function(String?) validarCampoObrigatorio;

  const _FormularioCartao({
    required this.formKey,
    required this.nomeController,
    required this.numeroController,
    required this.validadeController,
    required this.cvvController,
    required this.validarCampoObrigatorio,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Container(
        key: const ValueKey('cartao'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFFD3E2)),
        ),
        child: Column(
          children: [
            TextFormField(
              controller: nomeController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nome no cartao',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: validarCampoObrigatorio,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: numeroController,
              keyboardType: TextInputType.number,
              maxLength: 16,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Numero do cartao',
                prefixIcon: Icon(Icons.credit_card),
                counterText: '',
              ),
              validator: (valor) {
                if (valor == null || valor.trim().length < 13) {
                  return 'Informe um numero valido';
                }

                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: validadeController,
                    keyboardType: TextInputType.datetime,
                    maxLength: 5,
                    decoration: const InputDecoration(
                      labelText: 'Validade',
                      hintText: 'MM/AA',
                      counterText: '',
                    ),
                    validator: validarCampoObrigatorio,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: cvvController,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    obscureText: true,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'CVV',
                      counterText: '',
                    ),
                    validator: (valor) {
                      if (valor == null || valor.trim().length < 3) {
                        return 'CVV invalido';
                      }

                      return null;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
