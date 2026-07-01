import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets/coquette_widgets.dart';
import '../widgets/product_image.dart';
import 'pagamento_screen.dart';

class PedidoDetalheScreen extends StatefulWidget {
  final String pedidoId;
  final String status;
  final double total;
  final List itens;
  final String pagamentoStatus;
  final String? metodoPagamento;

  const PedidoDetalheScreen({
    super.key,
    required this.pedidoId,
    required this.status,
    required this.total,
    required this.itens,
    required this.pagamentoStatus,
    this.metodoPagamento,
  });

  @override
  State<PedidoDetalheScreen> createState() => _PedidoDetalheScreenState();
}

class _PedidoDetalheScreenState extends State<PedidoDetalheScreen> {
  Future<void> cancelarPedido() async {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return;
    }

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid)
        .collection('pedidos')
        .doc(widget.pedidoId)
        .update({
          'status': 'cancelado',
          'pagamentoStatus': 'cancelado',
          'dataCancelamento': FieldValue.serverTimestamp(),
        });

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Pedido cancelado.')));

    Navigator.pop(context);
  }

  Future<void> confirmarCancelamento() async {
    final deveCancelar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cancelar pedido?'),
          content: const Text(
            'O pedido sera marcado como cancelado e nao podera ser pago.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Voltar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Cancelar pedido'),
            ),
          ],
        );
      },
    );

    if (deveCancelar == true) {
      await cancelarPedido();
    }
  }

  void abrirPagamento() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PagamentoScreen(
          pedidoId: widget.pedidoId,
          total: widget.total,
          itens: widget.itens,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final podePagar =
        widget.pagamentoStatus == 'pendente' && widget.status != 'cancelado';
    final podeCancelar =
        widget.status != 'cancelado' && widget.pagamentoStatus != 'aprovado';

    return CoquetteScaffold(
      title: 'Detalhes do pedido',
      body: Column(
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
                        const Text(
                          'Resumo do pedido',
                          style: TextStyle(
                            color: CoquetteColors.muted,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'R\$ ${widget.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: CoquetteColors.accent,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _ResumoChip(texto: widget.status),
                            _ResumoChip(texto: widget.pagamentoStatus),
                            if (widget.metodoPagamento != null)
                              _ResumoChip(texto: widget.metodoPagamento!),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Codigo: ${widget.pedidoId}',
                          style: const TextStyle(
                            color: CoquetteColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  CoquetteCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          height: 42,
                          width: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE1EC),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.payments_outlined,
                            color: Color(0xFFFF5C98),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pagamento',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                widget.metodoPagamento == null
                                    ? 'Escolha Pix ou cadastre um cartao'
                                    : 'Pago com ${widget.metodoPagamento}',
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Produtos do pedido',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...widget.itens.map((item) {
                    if (item is! Map) {
                      return const SizedBox();
                    }

                    final nome = item['nome'] ?? 'Produto';
                    final produtoId = item['produtoId']?.toString() ?? '';
                    final imageAsset = item['imageAsset']?.toString();
                    final imageUrl = item['imageUrl']?.toString();
                    final preco = item['preco'] is num
                        ? (item['preco'] as num).toDouble()
                        : 0.0;
                    final quantidade = item['quantidade'] is num
                        ? (item['quantidade'] as num).toInt()
                        : 1;
                    final subtotal = item['subtotal'] is num
                        ? (item['subtotal'] as num).toDouble()
                        : preco * quantidade;

                    return CoquetteCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            height: 72,
                            width: 72,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE1EC),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ProductImage(
                              productId: produtoId,
                              productName: nome.toString(),
                              imageAsset: imageAsset,
                              imageUrl: imageUrl,
                              iconSize: 40,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nome.toString(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Quantidade: $quantidade',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Preco: R\$ ${preco.toStringAsFixed(2)}',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'R\$ ${subtotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Color(0xFFFF5C98),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          if (podePagar || podeCancelar)
            Container(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFFFD3E2))),
              ),
              child: Row(
                children: [
                  if (podeCancelar)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: confirmarCancelamento,
                        icon: const Icon(Icons.close, size: 18),
                        label: const Text('Cancelar'),
                      ),
                    ),
                  if (podeCancelar && podePagar) const SizedBox(width: 10),
                  if (podePagar)
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: abrirPagamento,
                          icon: const Icon(Icons.payments_outlined, size: 18),
                          label: const Text('Pagar agora'),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ResumoChip extends StatelessWidget {
  final String texto;

  const _ResumoChip({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: CoquetteColors.soft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        texto,
        style: const TextStyle(
          color: CoquetteColors.accent,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
