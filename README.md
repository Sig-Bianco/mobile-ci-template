# 📱 Mobile Android Fastlane Template

Template oficial para desenvolvimento, build e publicação de aplicativos
Android baseados em **Ionic/Angular/Capacitor**, com ambiente totalmente
encapsulado em **Docker**.

Este repositório fornece:

-   🧱 **Ambiente isolado** para build web (Node/Ionic) e build Android
    (Java 21)
-   ⚙️ **Dockerfile separados** (web e Android)
-   📦 **Suporte a Fastlane** para publicação automatizada na Play Store
-   🚀 **Fluxo local idêntico ao CI/CD**
-   🐳 Containers configurados com:
    -   Java **21**
    -   Android SDK completo
    -   build-tools 34
    -   platform-tools
    -   Fastlane 2.221.0
    -   Node 20
    -   Cache persistente (Gradle, npm, ADB)
-   🔄 Fluxo completo: **build web → cap sync → build Android → release
    → deploy**

## 🧩 Arquitetura do Template

    .
    ├── Dockerfile.web
    ├── Dockerfile.android
    ├── docker-compose.yml
    ├── entrypoint.sh
    ├── package.json
    ├── android/
    │   ├── app/
    │   ├── build.gradle
    │   └── fastlane/
    └── README.md

## 📦 1. Pré-Requisitos

-   Docker Desktop
-   40 GB livres
-   Node 18+ (opcional)
-   Credenciais Play Store (JSON)

## 🧱 2. Estrutura dos Containers

### 🟦 web-builder

-   Node 20, npm, Ionic/Vite
-   Responsável por build web e `cap sync`

### 🟩 android-publisher

-   Java 21, Android SDK, Gradle, Ruby, Fastlane
-   Responsável por build Android e publicação

## 🔄 3. Fluxo Completo

### 1️⃣ Build Web

    docker compose --profile web run --rm web_build

### 2️⃣ Sync Capacitor

    docker compose --profile android run --rm cap_sync

### 3️⃣ Build Debug

    docker compose --profile android run --rm android_debug

### 4️⃣ Build Release

    docker compose --profile android run --rm android_release

### 5️⃣ Deploy na Play Store

    docker compose --profile fastlane run --rm android_deploy

## 🔑 4. Assinatura

Arquivo:

    android/keys/release.jks

Variáveis:

    SIGNING_STORE_FILE
    SIGNING_STORE_PASSWORD
    SIGNING_KEY_ALIAS
    SIGNING_KEY_PASSWORD

## ⚙ 5. Ionic Dev

    docker compose --profile ionic up ionic

## 🧰 6. Volumes

  Volume             Descrição
  ------------------ --------------------------
  web-node-modules   node_modules persistente
  web-npm-cache      cache do npm
  gradle-cache       cache Gradle
  android-cache      configs Android
  sdk-cache          Android SDK persistente

## 📘 7. Compatibilidade Apple Silicon

Todos os serviços usam:

    platform: linux/amd64

## 📄 8. Java 21 no Projeto Android

Exemplo:

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_21
        targetCompatibility JavaVersion.VERSION_21
    }
    java {
        toolchain {
            languageVersion = JavaLanguageVersion.of(21)
        }
    }

## 🏁 Finalização

Este template padroniza todo o ciclo de desenvolvimento e publicação
Android para Ionic/Capacitor.
