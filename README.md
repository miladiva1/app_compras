# App Compras

## English

App Compras is an MVP/prototype of a shopping app built with Flutter and Firebase.

This project was created for study and demonstration purposes. It is not a real store: orders are saved in Firestore and the payment flow is simulated. There is no real charge, no card processing, and no integration with a payment gateway.

### Features

- Login and registration with Firebase Authentication.
- Product showcase with 10 products and local product images.
- Product detail page with options to add to cart or buy now.
- Shopping cart with quantity updates and item removal.
- Orders screen showing what the user purchased.
- Simulated Pix or credit card payment flow.

### Requirements

- Flutter installed.
- Dart SDK configured through Flutter.
- Firebase project configured.
- `android/app/google-services.json` available for Android builds.

### How to Run

Open the app folder:

```powershell
cd C:\Users\camila\Documents\meu_projeto_flutter\app_compras
```

Install dependencies:

```powershell
flutter pub get
```

Run on Chrome:

```powershell
flutter run -d chrome
```

Run on Windows:

```powershell
flutter run -d windows
```

Run on an Android emulator or device:

```powershell
flutter run
```

### Checks

Analyze the project:

```powershell
flutter analyze
```

Run tests:

```powershell
flutter test
```

### Payment Notice

The current payment flow is simulated. When Pix or card payment is confirmed, the order is marked as approved in Firestore, but no real payment is processed.

Card data entered in the app is only used to validate the form and demonstrate the checkout flow. This app should not be used in production without a real and secure payment integration.

## Portugues

App Compras e um MVP/prototipo de um aplicativo de compras desenvolvido com Flutter e Firebase.

Este projeto foi criado para estudo e demonstracao. Ele nao e uma loja real: os pedidos sao salvos no Firestore e o fluxo de pagamento e simulado. Nao ha cobranca real, processamento de cartao ou integracao com gateway de pagamento.

### Funcionalidades

- Login e cadastro com Firebase Authentication.
- Vitrine com 10 produtos e fotos locais.
- Tela de detalhes do produto com opcoes de adicionar ao carrinho ou comprar agora.
- Carrinho com ajuste de quantidade e remocao de itens.
- Tela de pedidos mostrando o que o usuario comprou.
- Fluxo de pagamento Pix ou cartao simulado.

### Requisitos

- Flutter instalado.
- Dart SDK configurado pelo Flutter.
- Projeto Firebase configurado.
- Arquivo `android/app/google-services.json` presente para builds Android.

### Como Executar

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

Rode no Windows:

```powershell
flutter run -d windows
```

Rode em um emulador ou dispositivo Android:

```powershell
flutter run
```

### Verificacao

Analise o projeto:

```powershell
flutter analyze
```

Rode os testes:

```powershell
flutter test
```

### Observacao sobre Pagamento

O pagamento atual e simulado. Ao confirmar Pix ou cartao, o pedido e marcado como aprovado no Firestore, mas nenhuma cobranca real e feita.

Os dados de cartao digitados servem apenas para validar o formulario e demonstrar o fluxo de checkout. O app nao deve ser usado em producao sem integrar uma solucao real e segura de pagamento.
