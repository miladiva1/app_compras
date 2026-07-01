# App Compras

Aplicativo Flutter de compras com login, vitrine de produtos, carrinho, pedidos e pagamento simulado.

## Funcionalidades

- Login e cadastro com Firebase Authentication.
- Vitrine com 10 produtos e fotos locais.
- Detalhe do produto com opcoes de adicionar ao carrinho ou comprar agora.
- Carrinho com ajuste de quantidade e remocao de itens.
- Tela de pedidos mostrando o que foi comprado.
- Pagamento Pix ou cartao simulado.

## Requisitos

- Flutter instalado.
- Dart SDK configurado pelo Flutter.
- Projeto Firebase configurado.
- Arquivo `android/app/google-services.json` presente para rodar no Android.

## Como executar

Entre na pasta do app:

```powershell
cd C:\Users\camila\Documents\meu_projeto_flutter\app_compras
```

Baixe as dependencias:

```powershell
flutter pub get
```

Rode no Chrome:

```powershell
flutter run -d chrome
```

Ou rode no Windows:

```powershell
flutter run -d windows
```

Ou rode em um emulador/dispositivo Android:

```powershell
flutter run
```

## Verificacao

Para procurar erros no projeto:

```powershell
flutter analyze
```

Para rodar os testes:

```powershell
flutter test
```

## Observacao sobre pagamento

O pagamento atual e simulado. Ao confirmar Pix ou cartao, o pedido e marcado como aprovado no Firestore, mas nenhuma cobranca real e feita.
