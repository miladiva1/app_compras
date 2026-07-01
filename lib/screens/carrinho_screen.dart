import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets/coquette_widgets.dart';
import '../widgets/product_image.dart';
import 'pedidos_screen.dart';

class CarrinhoScreen extends StatelessWidget {
  const CarrinhoScreen({super.key});

  Future<void> aumentarQuantidade(String produtoId) async {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return;
    }

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid)
        .collection('carrinho')
        .doc(produtoId)
        .update({'quantidade': FieldValue.increment(1)});
  }

  Future<void> diminuirQuantidade(String produtoId, int quantidadeAtual) async {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return;
    }

    final produtoRef = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid)
        .collection('carrinho')
        .doc(produtoId);

    if (quantidadeAtual <= 1) {
      await produtoRef.delete();
    } else {
      await produtoRef.update({'quantidade': FieldValue.increment(-1)});
    }
  }

  Future<void> removerProduto(String produtoId) async {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return;
    }

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid)
        .collection('carrinho')
        .doc(produtoId)
        .delete();
  }

  Future<void> finalizarCompra(BuildContext context) async {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return;
    }

    final carrinhoRef = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid)
        .collection('carrinho');

    final carrinhoSnapshot = await carrinhoRef.get();

    if (carrinhoSnapshot.docs.isEmpty) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Seu carrinho está vazio.')));

      return;
    }

    double total = 0;
    final List<Map<String, dynamic>> itens = [];

    for (final item in carrinhoSnapshot.docs) {
      final dados = item.data();

      final preco = dados['preco'] is num
          ? (dados['preco'] as num).toDouble()
          : 0.0;

      final quantidade = dados['quantidade'] is num
          ? (dados['quantidade'] as num).toInt()
          : 1;

      total += preco * quantidade;

      itens.add({
        'produtoId': item.id,
        'nome': dados['nome'] ?? 'Produto',
        'preco': preco,
        'imageAsset': dados['imageAsset'],
        'imageUrl': dados['imageUrl'],
        'quantidade': quantidade,
        'subtotal': preco * quantidade,
      });
    }

    final pedidoRef = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(usuario.uid)
        .collection('pedidos')
        .doc();

    await pedidoRef.set({
      'total': total,
      'status': 'aguardando pagamento',
      'pagamentoStatus': 'pendente',
      'metodoPagamento': null,
      'data': FieldValue.serverTimestamp(),
      'itens': itens,
    });

    for (final item in carrinhoSnapshot.docs) {
      await item.reference.delete();
    }

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pedido criado! Agora escolha a forma de pagamento.'),
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            PedidosScreen(abrirPagamentoPedidoId: pedidoRef.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return const Scaffold(
        body: Center(child: Text('Usuário não encontrado.')),
      );
    }

    return CoquetteScaffold(
      title: 'Meu carrinho',
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('usuarios')
            .doc(usuario.uid)
            .collection('carrinho')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Erro ao carregar carrinho.'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final itens = snapshot.data!.docs;

          if (itens.isEmpty) {
            return const Center(child: Text('Seu carrinho está vazio.'));
          }

          double total = 0;

          for (final item in itens) {
            final dados = item.data() as Map<String, dynamic>;

            final preco = dados['preco'] is num
                ? (dados['preco'] as num).toDouble()
                : 0.0;

            final quantidade = dados['quantidade'] is num
                ? (dados['quantidade'] as num).toInt()
                : 1;

            total += preco * quantidade;
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(18),
                  itemCount: itens.length,
                  itemBuilder: (context, index) {
                    final item = itens[index];
                    final dados = item.data() as Map<String, dynamic>;

                    final nome = dados['nome'] ?? 'Produto';
                    final imageAsset = dados['imageAsset']?.toString();
                    final imageUrl = dados['imageUrl']?.toString();

                    final preco = dados['preco'] is num
                        ? (dados['preco'] as num).toDouble()
                        : 0.0;

                    final quantidade = dados['quantidade'] is num
                        ? (dados['quantidade'] as num).toInt()
                        : 1;

                    return CoquetteCard(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            height: 82,
                            width: 82,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE1EC),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: ProductImage(
                              productId: item.id,
                              productName: nome.toString(),
                              imageAsset: imageAsset,
                              imageUrl: imageUrl,
                              iconSize: 42,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nome,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'R\$ ${preco.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: Color(0xFFFF5C98),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        diminuirQuantidade(item.id, quantidade);
                                      },
                                      child: Container(
                                        height: 30,
                                        width: 30,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFE1EC),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.remove,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Text(
                                        quantidade.toString(),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        aumentarQuantidade(item.id);
                                      },
                                      child: Container(
                                        height: 30,
                                        width: 30,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFF7AAE),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.add,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              IconButton(
                                onPressed: () {
                                  removerProduto(item.id);
                                },
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                              ),
                              Text(
                                'R\$ ${(preco * quantidade).toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total do pedido',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        Text(
                          'R\$ ${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFF5C98),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          finalizarCompra(context);
                        },
                        child: const Text('Fazer pedido'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
