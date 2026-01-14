# tictactoe_vertex (Flutter) — Login Google + Vertex AI (sem backend)

Este app Flutter:
- Usuário faz login com Google (OAuth)
- App pega access token com scope `cloud-platform`
- App chama Vertex AI (Gemini) via REST para escolher a jogada da IA
- Salva placar e histórico localmente (SharedPreferences)
- Duas telas: Jogo e Estatísticas

## 1) Requisitos
- Flutter instalado
- Android Studio / SDK
- Projeto no Google Cloud com:
  - Vertex AI API habilitada
  - Billing vinculado (geralmente necessário)
  - Você (e/ou emails autorizados) com role **Vertex AI User** no IAM
  - OAuth Client ID (Android) configurado com PACKAGE NAME e SHA-1

## 2) Configurar Google Cloud (resumo)
1. IAM → conceder acesso ao(s) email(s) que vão usar o app:
   - Role: Vertex AI User
2. APIs → habilitar Vertex AI API
3. OAuth consent screen (External) configurado
4. Credenciais → Criar credencial → OAuth client ID → Android
   - Package name: `com.gustavo.tictactoe_vertex` (ou altere e use o seu)
   - SHA-1: pegue com:
     `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android`

## 3) Configurar o app
Abra `lib/config.dart` e defina:
- `gcpProjectId` = ID do projeto (não é o nome)
- `gcpLocation` = ex: us-central1
- `vertexModel` = ex: gemini-1.5-flash

## 4) Rodar
```bash
flutter pub get
flutter run
```

## Observações
- Para "qualquer pessoa" usar sem você autorizar no IAM, o correto é backend proxy.
- Este app é ideal para demonstração/trabalho: você autoriza os emails no IAM do projeto.
