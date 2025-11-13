# Makefile
# Atalhos para facilitar o uso do docker compose no template mobile (Ionic + Android + Fastlane)

# Variáveis
DC       ?= docker compose
PROJECT  ?= mobile-android-fastlane-template

.PHONY: help \
        build-images build-web cap-sync \
        android-debug android-release android-deploy \
        ionic-up ionic-down \
        logs-android logs-web \
        clean-containers clean-volumes clean-all

# =========================
# Ajuda
# =========================

help:
	@echo ""
	@echo "📱 $(PROJECT) - Atalhos Docker"
	@echo ""
	@echo "Comandos principais:"
	@echo "  make build-images      - Build das imagens web-builder e android-publisher"
	@echo "  make build-web         - Build da aplicação web (npm run build)"
	@echo "  make cap-sync          - npx cap sync android (usa artefato web gerado)"
	@echo "  make android-debug     - Build APK debug (via Fastlane ou Gradle, conforme compose)"
	@echo "  make android-release   - Build AAB release"
	@echo "  make android-deploy    - Deploy na Play Store via Fastlane"
	@echo ""
	@echo "Dev server:"
	@echo "  make ionic-up          - Sobe o servidor Ionic/Vite no container"
	@echo "  make ionic-down        - Para o servidor Ionic"
	@echo ""
	@echo "Logs e limpeza:"
	@echo "  make logs-android      - Logs do android-publisher (builds)"
	@echo "  make logs-web          - Logs do web-builder/ionic"
	@echo "  make clean-containers  - Remove containers parados do projeto"
	@echo "  make clean-volumes     - Remove volumes locais (caches Gradle/npm/SDK)"
	@echo "  make clean-all         - Limpa containers + volumes + imagens do projeto"
	@echo ""

# =========================
# Build das imagens
# =========================

build-images:
	$(DC) build web-builder android-publisher

# =========================
# Fluxo Web / Capacitor
# =========================

# Build da aplicação web (gera www/ ou dist/)
build-web:
	$(DC) --profile web run --rm web_build

# Sync Capacitor -> Android (precisa do artefato web já buildado)
cap-sync:
	$(DC) --profile android run --rm cap_sync

# =========================
# Fluxo Android (Debug / Release / Deploy)
# =========================

# Build APK debug (Fastlane lane build_debug ou ./gradlew assembleDebug, conforme docker-compose)
android-debug:
	$(DC) --profile android run --rm android_debug

# Build AAB release
android-release:
	$(DC) --profile android run --rm android_release

# Deploy na Play Store via Fastlane
android-deploy:
	$(DC) --profile fastlane run --rm android_deploy

# =========================
# Dev server Ionic
# =========================

ionic-up:
	$(DC) --profile ionic up ionic

ionic-down:
	$(DC) --profile ionic down

# =========================
# Logs (útil pra debug)
# =========================

logs-android:
	$(DC) logs -f android-publisher

logs-web:
	$(DC) logs -f web-builder

# =========================
# Limpeza
# =========================

clean-containers:
	$(DC) down

clean-volumes:
	$(DC) down -v || true

clean-all:
	$(DC) down -v || true
	@echo "Removendo imagens do projeto (se existirem)..."
	-docker rmi local/web-builder:node 2>/dev/null || true
	-docker rmi local/android-publisher:java21 2>/dev/null || true
