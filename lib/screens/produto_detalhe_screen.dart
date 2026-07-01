import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets/coquette_widgets.dart';
import '../widgets/product_image.dart';
import 'pagamento_screen.dart';

class ProdutoDetalheScreen extends StatefulWidget {
  final String produtoId;
  final String nome;
  final String descricao;
  final double preco;
  final String imageAsset;
  final String imageUrl;

  const ProdutoDetalheScreen({
    super.key,
    required this.produtoId,
    required this.nome,
    required this.descricao,
    required this.preco,
    required this.imageAsset,
    required this.imageUrl,
  });

  @override
  State<ProdutoDetalheScreen> createState() => _ProdutoDetalheScreenState();
}

class _ProdutoDetalheScreenState extends State<ProdutoDetalheScreen> {
  bool carregando = false;
  bool comprando = false;

  Future<void> adicionarAoCarrinho() async {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return;
    }

    setState(() {
      carregando = true;
    });

    try {
      final produtoRef = FirebaseFirestore.instance
          .collection('usuarios')
          .doc(usuario.uid)
          .collection('carrinho')
          .doc(widget.produtoId);

      final produtoCarrinho = await produtoRef.get();

      if (produtoCarrinho.exists) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Esse produto ja esta no carrinho.')),
        );

        return;
      }

      await produtoRef.set({
        'nome': widget.nome,
        'descricao': widget.descricao,
        'preco': widget.preco,
        'imageAsset': widget.imageAsset,
        'imageUrl': widget.imageUrl,
        'quantidade': 1,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produto adicionado ao carrinho!')),
      );
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nao foi possivel adicionar o produto.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          carregando = false;
        });
      }
    }
  }

  Future<void> comprarAgora() async {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return;
    }

    setState(() {
      comprando = true;
    });

    try {
      final item = {
        'produtoId': widget.produtoId,
        'nome': widget.nome,
        'preco': widget.preco,
        'imageAsset': widget.imageAsset,
        'imageUrl': widget.imageUrl,
        'quantidade': 1,
        'subtotal': widget.preco,
      };

      final pedidoRef = FirebaseFirestore.instance
          .collection('usuarios')
          .doc(usuario.uid)
          .collection('pedidos')
          .doc();

      await pedidoRef.set({
        'total': widget.preco,
        'status': 'aguardando pagamento',
        'pagamentoStatus': 'pendente',
        'metodoPagamento': null,
        'data': FieldValue.serverTimestamp(),
        'itens': [item],
      });

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PagamentoScreen(
            pedidoId: pedidoRef.id,
            total: widget.preco,
            itens: [item],
          ),
        ),
      );
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nao foi possivel iniciar a compra.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          comprando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CoquetteScaffold(
      title: 'Detalhes do produto',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CoquetteCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerRight,
                    child: CoquetteBow(size: 56, rotation: 0.12),
                  ),
                  SizedBox(
                    height: 250,
                    child: ProductImage(
                      productId: widget.produtoId,
                      productName: widget.nome,
                      imageAsset: widget.imageAsset,
                      imageUrl: widget.imageUrl,
                      iconSize: 104,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Text(
              widget.nome,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: CoquetteColors.text,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.descricao,
              style: const TextStyle(
                fontSize: 17,
                color: CoquetteColors.muted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: CoquetteColors.soft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: CoquetteColors.border),
                  ),
                  child: Text(
                    'R\$ ${widget.preco.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: CoquetteColors.accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Descricao',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: CoquetteColors.text,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Produto escolhido para facilitar sua rotina, com design bonito e pensado para o dia a dia.',
              style: TextStyle(
                fontSize: 15,
                color: CoquetteColors.muted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: carregando || comprando
                          ? null
                          : adicionarAoCarrinho,
                      icon: const Icon(Icons.shopping_cart),
                      label: Text(carregando ? 'Adicionando...' : 'Adicionar'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: carregando || comprando ? null : comprarAgora,
                      icon: const Icon(Icons.credit_card),
                      label: Text(comprando ? 'Abrindo...' : 'Comprar agora'),
                    ),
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
