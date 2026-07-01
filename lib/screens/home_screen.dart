import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets/coquette_widgets.dart';
import '../widgets/product_image.dart';
import 'carrinho_screen.dart';
import 'login.dart';
import 'pedidos_screen.dart';
import 'produto_detalhe_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<Map<String, Object>> produtosPadrao = [
    {
      'id': 'smart-tv-43',
      'nome': 'Smart TV 43 Polegadas',
      'descricao': 'Imagem nitida para filmes, series e jogos.',
      'preco': 1899.90,
      'categoria': 'Eletronicos',
    },
    {
      'id': 'fone-bluetooth',
      'nome': 'Fone Bluetooth',
      'descricao': 'Som limpo para rotina, chamadas e musicas.',
      'preco': 99.90,
      'categoria': 'Eletronicos',
    },
    {
      'id': 'air-fryer',
      'nome': 'Air Fryer 4L',
      'descricao': 'Preparo rapido com menos oleo no dia a dia.',
      'preco': 329.90,
      'categoria': 'Cozinha',
    },
    {
      'id': 'liquidificador',
      'nome': 'Liquidificador',
      'descricao': 'Ideal para vitaminas, massas e molhos.',
      'preco': 119.90,
      'categoria': 'Cozinha',
    },
    {
      'id': 'kit-skincare',
      'nome': 'Kit Skincare',
      'descricao': 'Cuidados basicos para a rotina da pele.',
      'preco': 119.90,
      'categoria': 'Beleza',
    },
    {
      'id': 'jogo-cama',
      'nome': 'Jogo de Cama',
      'descricao': 'Conforto macio para renovar o quarto.',
      'preco': 159.90,
      'categoria': 'Casa',
    },
    {
      'id': 'tenis-casual',
      'nome': 'Tenis Casual',
      'descricao': 'Leve, bonito e facil de combinar.',
      'preco': 179.90,
      'categoria': 'Moda',
    },
    {
      'id': 'mochila-estudos',
      'nome': 'Mochila para Estudos',
      'descricao': 'Espacosa para notebook, livros e acessorios.',
      'preco': 139.90,
      'categoria': 'Papelaria',
    },
    {
      'id': 'comedouro-pet',
      'nome': 'Comedouro Pet',
      'descricao': 'Bonito e facil de limpar.',
      'preco': 42.90,
      'categoria': 'Pet',
    },
    {
      'id': 'cadeira-escritorio',
      'nome': 'Cadeira de Escritorio',
      'descricao': 'Mais ergonomia para estudar e trabalhar.',
      'preco': 399.90,
      'categoria': 'Moveis',
    },
  ];

  Future<void> sair(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  static String imagemLocalProduto(String produtoId) {
    return switch (produtoId) {
      'smart-tv-43' => 'assets/images/products/smart_tv_43.png',
      'fone-bluetooth' => 'assets/images/products/fone_bluetooth.png',
      'air-fryer' => 'assets/images/products/air_fryer.png',
      'liquidificador' => 'assets/images/products/liquidificador.png',
      'kit-skincare' => 'assets/images/products/kit_skincare.png',
      'jogo-cama' => 'assets/images/products/jogo_cama.png',
      'tenis-casual' => 'assets/images/products/tenis_casual.png',
      'mochila-estudos' => 'assets/images/products/mochila_estudos.png',
      'comedouro-pet' => 'assets/images/products/comedouro_pet.png',
      'cadeira-escritorio' => 'assets/images/products/cadeira_escritorio.png',
      _ => '',
    };
  }

  Future<void> popularProdutos(BuildContext context) async {
    try {
      final batch = FirebaseFirestore.instance.batch();
      final produtosRef = FirebaseFirestore.instance.collection('produtos');
      const produtosAntigosParaRemover = [
        'teclado-rosa',
        'mouse-wireless',
        'headset-gamer',
        'mousepad-xl',
        'suporte-notebook',
        'webcam-hd',
        'hub-usb',
        'luminaria-led',
        'caixa-som-portatil',
        'jogo-panelas',
        'secador-cabelo',
        'paleta-maquiagem',
        'luminaria-mesa',
        'organizador-multiuso',
        'moletom-basico',
        'bolsa-transversal',
        'caderno-universitario',
        'canetas-coloridas',
        'tapete-yoga',
        'garrafa-termica',
        'halteres-emborrachados',
        'cama-pet',
        'brinquedo-pet',
        'cafeteira-eletrica',
        'aspirador-po',
        'ventilador-mesa',
        'mesa-lateral',
        'estante-livros',
      ];

      for (final produtoId in produtosAntigosParaRemover) {
        batch.delete(produtosRef.doc(produtoId));
      }

      for (final produto in produtosPadrao) {
        final produtoId = produto['id'].toString();

        batch.set(produtosRef.doc(produtoId), {
          'nome': produto['nome'],
          'descricao': produto['descricao'],
          'preco': produto['preco'],
          'categoria': produto['categoria'],
          'imageAsset': imagemLocalProduto(produtoId),
          'imageUrl': null,
        }, SetOptions(merge: true));
      }

      await batch.commit();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produtos enviados para o Firestore!')),
      );
    } catch (erro) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nao foi possivel enviar os produtos.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = FirebaseAuth.instance.currentUser;

    return CoquetteScaffold(
      title: 'App Compras',
      actions: [
        IconButton(
          icon: const Icon(Icons.receipt_long),
          tooltip: 'Meus pedidos',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PedidosScreen()),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.shopping_cart),
          tooltip: 'Carrinho',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CarrinhoScreen()),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.logout),
          tooltip: 'Sair',
          onPressed: () {
            sair(context);
          },
        ),
      ],
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ola, ${usuario?.displayName ?? 'usuario'}!',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: CoquetteColors.text,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Encontre produtos para o seu dia a dia',
              style: TextStyle(fontSize: 16, color: CoquetteColors.muted),
            ),
            const SizedBox(height: 24),
            const Text(
              'Produtos disponiveis',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: CoquetteColors.text,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('produtos')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Erro ao carregar produtos.'),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final idsProdutosAtivos = produtosPadrao
                      .map((produto) => produto['id'].toString())
                      .toSet();
                  final produtosFirestore = snapshot.data!.docs
                      .where(
                        (documento) => idsProdutosAtivos.contains(documento.id),
                      )
                      .map((documento) {
                        final produto =
                            documento.data() as Map<String, dynamic>;

                        return {
                          'id': documento.id,
                          'nome': produto['nome'] ?? 'Sem nome',
                          'descricao': produto['descricao'] ?? 'Sem descricao',
                          'preco': produto['preco'] ?? 0.0,
                          'imageAsset': produto['imageAsset'],
                          'imageUrl': produto['imageUrl'],
                        };
                      })
                      .toList();

                  final idsFirestore = produtosFirestore
                      .map((produto) => produto['id'].toString())
                      .toSet();
                  final produtosLocaisNaoCadastrados = produtosPadrao
                      .where(
                        (produto) =>
                            !idsFirestore.contains(produto['id'].toString()),
                      )
                      .toList();
                  final produtos = [
                    ...produtosFirestore,
                    ...produtosLocaisNaoCadastrados,
                  ];

                  return GridView.builder(
                    itemCount: produtos.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.75,
                        ),
                    itemBuilder: (context, index) {
                      final produto = produtos[index];
                      final produtoId = produto['id'].toString();
                      final nome = produto['nome'].toString();
                      final descricao = produto['descricao'].toString();
                      final imageAsset =
                          produto['imageAsset']?.toString().trim().isNotEmpty ??
                              false
                          ? produto['imageAsset'].toString()
                          : imagemLocalProduto(produtoId);
                      final imageUrl = produto['imageUrl']?.toString() ?? '';
                      final valorPreco = produto['preco'];
                      final preco = valorPreco is num
                          ? valorPreco.toDouble()
                          : double.tryParse(valorPreco.toString()) ?? 0.0;

                      return InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProdutoDetalheScreen(
                                produtoId: produtoId,
                                nome: nome,
                                descricao: descricao,
                                preco: preco,
                                imageAsset: imageAsset,
                                imageUrl: imageUrl,
                              ),
                            ),
                          );
                        },
                        child: CoquetteCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Center(
                                  child: ProductImage(
                                    productId: produtoId,
                                    productName: nome,
                                    imageAsset: imageAsset,
                                    imageUrl: imageUrl,
                                    iconSize: 54,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                nome,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: CoquetteColors.text,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                descricao,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: CoquetteColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'R\$ ${preco.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: CoquetteColors.accent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
