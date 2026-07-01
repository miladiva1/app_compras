import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets/coquette_widgets.dart';
import 'pagamento_screen.dart';
import 'pedido_detalhe_screen.dart';

class PedidosScreen extends StatefulWidget {
  final String? abrirPagamentoPedidoId;

  const PedidosScreen({super.key, this.abrirPagamentoPedidoId});

  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  bool pagamentoInicialAberto = false;

  Future<void> cancelarPedido(String pedidoId) async {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return;
    }

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid)
        .collection('pedidos')
        .doc(pedidoId)
        .update({
          'status': 'cancelado',
          'pagamentoStatus': 'cancelado',
          'dataCancelamento': FieldValue.serverTimestamp(),
        });

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Pedido cancelado.')));
  }

  Future<void> confirmarCancelamento(String pedidoId) async {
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
      await cancelarPedido(pedidoId);
    }
  }

  void abrirPagamento({
    required String pedidoId,
    required double total,
    required List itens,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            PagamentoScreen(pedidoId: pedidoId, total: total, itens: itens),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return const Scaffold(
        body: Center(child: Text('Usuario nao encontrado.')),
      );
    }

    return CoquetteScaffold(
      title: 'Meus pedidos',
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('usuarios')
            .doc(usuario.uid)
            .collection('pedidos')
            .orderBy('data', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Erro ao carregar pedidos.'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final pedidos = snapshot.data!.docs;

          if (pedidos.isEmpty) {
            return const Center(
              child: Text('Voce ainda nao fez nenhum pedido.'),
            );
          }

          abrirPagamentoInicial(pedidos);

          return ListView.builder(
            padding: const EdgeInsets.all(18),
            itemCount: pedidos.length,
            itemBuilder: (context, index) {
              final pedidoDoc = pedidos[index];
              final pedido = pedidoDoc.data() as Map<String, dynamic>;

              final total = pedido['total'] is num
                  ? (pedido['total'] as num).toDouble()
                  : 0.0;
              final status = pedido['status']?.toString() ?? 'sem status';
              final pagamentoStatus =
                  pedido['pagamentoStatus']?.toString() ?? 'pendente';
              final metodoPagamento = pedido['metodoPagamento']?.toString();
              final itens = pedido['itens'] is List
                  ? pedido['itens'] as List
                  : [];
              final quantidadeTotal = contarUnidades(itens);
              final podePagar =
                  pagamentoStatus == 'pendente' && status != 'cancelado';
              final podeCancelar =
                  status != 'cancelado' && pagamentoStatus != 'aprovado';

              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PedidoDetalheScreen(
                        pedidoId: pedidoDoc.id,
                        status: status,
                        total: total,
                        itens: itens,
                        pagamentoStatus: pagamentoStatus,
                        metodoPagamento: metodoPagamento,
                      ),
                    ),
                  );
                },
                child: CoquetteCard(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 54,
                        width: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE1EC),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.receipt_long,
                          color: Color(0xFFFF5C98),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pedido ${index + 1}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _StatusChip(
                                  texto: status,
                                  ativo: status != 'cancelado',
                                ),
                                _StatusChip(
                                  texto: pagamentoStatus,
                                  ativo: pagamentoStatus == 'aprovado',
                                ),
                                if (metodoPagamento != null)
                                  _StatusChip(
                                    texto: metodoPagamento,
                                    ativo: true,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Produtos: ${itens.length} - Unidades: $quantidadeTotal',
                              style: const TextStyle(color: Colors.grey),
                            ),
                            if (podePagar || podeCancelar) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  if (podePagar)
                                    FilledButton.icon(
                                      onPressed: () {
                                        abrirPagamento(
                                          pedidoId: pedidoDoc.id,
                                          total: total,
                                          itens: itens,
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.payments_outlined,
                                        size: 18,
                                      ),
                                      label: const Text('Pagar agora'),
                                    ),
                                  if (podeCancelar)
                                    OutlinedButton.icon(
                                      onPressed: () {
                                        confirmarCancelamento(pedidoDoc.id);
                                      },
                                      icon: const Icon(Icons.close, size: 18),
                                      label: const Text('Cancelar'),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'R\$ ${total.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Color(0xFFFF5C98),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Icon(Icons.chevron_right, color: Colors.grey),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void abrirPagamentoInicial(List<QueryDocumentSnapshot<Object?>> pedidos) {
    if (widget.abrirPagamentoPedidoId == null || pagamentoInicialAberto) {
      return;
    }

    final pedidosEncontrados = pedidos
        .where((pedido) => pedido.id == widget.abrirPagamentoPedidoId)
        .toList();

    if (pedidosEncontrados.isEmpty) {
      return;
    }

    pagamentoInicialAberto = true;
    final pedidoDoc = pedidosEncontrados.first;
    final pedido = pedidoDoc.data() as Map<String, dynamic>;
    final total = pedido['total'] is num
        ? (pedido['total'] as num).toDouble()
        : 0.0;
    final itens = pedido['itens'] is List ? pedido['itens'] as List : [];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      abrirPagamento(pedidoId: pedidoDoc.id, total: total, itens: itens);
    });
  }

  int contarUnidades(List itens) {
    var quantidadeTotal = 0;

    for (final item in itens) {
      if (item is Map && item['quantidade'] is num) {
        quantidadeTotal += (item['quantidade'] as num).toInt();
      }
    }

    return quantidadeTotal;
  }
}

class _StatusChip extends StatelessWidget {
  final String texto;
  final bool ativo;

  const _StatusChip({required this.texto, required this.ativo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ativo ? const Color(0xFFFFE1EC) : const Color(0xFFF1F1F1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: ativo ? const Color(0xFFFF5C98) : Colors.grey,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
