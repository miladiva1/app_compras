import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/coquette_widgets.dart';
import 'cadastro_screen.dart';
import 'home_screen.dart';
import 'recuperar_senha_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _lembrarContaKey = 'lembrar_conta';
  static const _emailLembradoKey = 'email_lembrado';

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _senhaFocusNode = FocusNode();

  bool carregando = false;
  bool lembrarConta = false;

  @override
  void initState() {
    super.initState();
    carregarContaLembrada();
  }

  @override
  void dispose() {
    _emailFocusNode.dispose();
    _senhaFocusNode.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> carregarContaLembrada() async {
    final preferencias = await SharedPreferences.getInstance();
    final deveLembrar = preferencias.getBool(_lembrarContaKey) ?? false;
    final emailSalvo = preferencias.getString(_emailLembradoKey) ?? '';

    if (!mounted) return;

    setState(() {
      lembrarConta = deveLembrar;

      if (deveLembrar) {
        _emailController.text = emailSalvo;
      }
    });
  }

  Future<void> salvarPreferenciaConta() async {
    final preferencias = await SharedPreferences.getInstance();

    if (lembrarConta) {
      await preferencias.setBool(_lembrarContaKey, true);
      await preferencias.setString(
        _emailLembradoKey,
        _emailController.text.trim(),
      );
    } else {
      await preferencias.setBool(_lembrarContaKey, false);
      await preferencias.remove(_emailLembradoKey);
    }
  }

  Future<void> entrar() async {
    if (carregando || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      carregando = true;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _senhaController.text.trim(),
      );

      await salvarPreferenciaConta();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } on FirebaseAuthException catch (erro) {
      String mensagem = 'Nao foi possivel fazer login.';

      if (erro.code == 'invalid-credential' ||
          erro.code == 'user-not-found' ||
          erro.code == 'wrong-password') {
        mensagem = 'E-mail ou senha incorretos.';
      } else if (erro.code == 'invalid-email') {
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
    return Shortcuts(
      shortcuts: {
        LogicalKeySet(LogicalKeyboardKey.enter): const ActivateIntent(),
        LogicalKeySet(LogicalKeyboardKey.numpadEnter): const ActivateIntent(),
      },
      child: Actions(
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              entrar();
              return null;
            },
          ),
        },
        child: Focus(autofocus: true, child: _buildLoginScaffold(context)),
      ),
    );
  }

  Widget _buildLoginScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F9),
      body: SafeArea(
        child: Stack(
          children: [
            const Positioned(
              top: 28,
              right: 22,
              child: CoquetteBow(size: 82, rotation: 0.14),
            ),
            const Positioned(
              top: 118,
              left: 22,
              child: CoquetteDonut(size: 58),
            ),
            const Positioned(
              bottom: 110,
              right: 30,
              child: CoquetteDonut(size: 74),
            ),
            const Positioned(
              bottom: 34,
              left: 28,
              child: CoquetteBow(size: 58, rotation: -0.2),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: CoquetteCard(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Align(
                            alignment: Alignment.center,
                            child: CoquetteBow(size: 76, rotation: 0),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Bem-vinda!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3A2630),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Entre na sua conta e continue suas comprinhas.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: Color(0xFF8F6D7A),
                            ),
                          ),
                          const SizedBox(height: 28),
                          TextFormField(
                            controller: _emailController,
                            focusNode: _emailFocusNode,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            onFieldSubmitted: (_) {
                              _senhaFocusNode.requestFocus();
                            },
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
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _senhaController,
                            focusNode: _senhaFocusNode,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            onEditingComplete: entrar,
                            onFieldSubmitted: (_) {
                              entrar();
                            },
                            decoration: const InputDecoration(
                              labelText: 'Senha',
                              prefixIcon: Icon(Icons.lock_outline),
                            ),
                            validator: (valor) {
                              if (valor == null || valor.isEmpty) {
                                return 'Digite sua senha';
                              }

                              if (valor.length < 6) {
                                return 'A senha precisa ter pelo menos 6 caracteres';
                              }

                              return null;
                            },
                          ),
                          const SizedBox(height: 8),
                          CheckboxListTile(
                            value: lembrarConta,
                            onChanged: (valor) {
                              setState(() {
                                lembrarConta = valor ?? false;
                              });
                            },
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: const Color(0xFFFF7AAE),
                            title: const Text(
                              'Lembrar minha conta neste computador',
                              style: TextStyle(color: Color(0xFF5A4650)),
                            ),
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed: carregando ? null : entrar,
                              icon: Icon(
                                carregando
                                    ? Icons.hourglass_empty
                                    : Icons.favorite,
                                size: 18,
                              ),
                              label: Text(
                                carregando ? 'Entrando...' : 'Entrar',
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const RecuperarSenhaScreen(),
                                ),
                              );
                            },
                            child: const Text('Esqueci minha senha'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CadastroScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.person_add_alt_1, size: 18),
                            label: const Text('Criar conta'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
