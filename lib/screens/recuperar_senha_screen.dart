import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets/coquette_widgets.dart';

class RecuperarSenhaScreen extends StatefulWidget {
  const RecuperarSenhaScreen({super.key});

  @override
  State<RecuperarSenhaScreen> createState() => _RecuperarSenhaScreenState();
}

class _RecuperarSenhaScreenState extends State<RecuperarSenhaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool carregando = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> enviarEmailRecuperacao() async {
    if (carregando || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      carregando = true;
    });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: _emailController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Se houver uma conta com este e-mail, enviaremos um link de recuperacao.',
          ),
        ),
      );
    } on FirebaseAuthException catch (erro) {
      String mensagem = 'Nao foi possivel enviar o e-mail.';

      if (erro.code == 'invalid-email') {
        mensagem = 'Digite um e-mail valido.';
      }

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(mensagem)));
    } finally {
      if (mounted) {
        setState(() {
          carregando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CoquetteScaffold(
      title: 'Recuperar senha',
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: CoquetteCard(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Align(
                      alignment: Alignment.center,
                      child: CoquetteDonut(size: 76),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Esqueceu sua senha?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: CoquetteColors.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Digite seu e-mail e enviaremos um link para redefinir sua senha.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: CoquetteColors.muted),
                    ),
                    const SizedBox(height: 26),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => enviarEmailRecuperacao(),
                      decoration: const InputDecoration(
                        labelText: 'E-mail',
                        prefixIcon: Icon(Icons.mail_outline),
                      ),
                      validator: (valor) {
                        if (valor == null || valor.trim().isEmpty) {
                          return 'Digite seu e-mail';
                        }

                        if (!valor.contains('@')) {
                          return 'Digite um e-mail valido';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: carregando ? null : enviarEmailRecuperacao,
                        icon: const Icon(Icons.favorite, size: 18),
                        label: Text(carregando ? 'Enviando...' : 'Enviar link'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
