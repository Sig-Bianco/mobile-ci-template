# syntax=docker/dockerfile:1.7
# Imagem para build/publish Android com Java 21 + Fastlane

FROM eclipse-temurin:21-jdk-jammy

ARG DEBIAN_FRONTEND=noninteractive
ARG FASTLANE_VERSION=2.221.0
ARG ANDROID_COMPONENTS="platform-tools build-tools;34.0.0 platforms;android-34"
ARG CMDLINE_TOOLS_ZIP_URL="https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"

# Variáveis principais
ENV ANDROID_SDK_ROOT=/opt/android-sdk \
    ANDROID_HOME=/opt/android-sdk \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    GRADLE_USER_HOME=/home/android/.gradle \
    ANDROID_AVD_HOME=/home/android/.android/avd

# Sistema base + Ruby (Java 21 já vem da imagem base)
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl unzip git bash tzdata fontconfig \
      ruby-full \
    && rm -rf /var/lib/apt/lists/*

# Usuário não-root
ARG CI_USER=android
ARG CI_UID=10001
ARG CI_GID=10001

RUN groupadd -g ${CI_GID} ${CI_USER} && \
    useradd -m -u ${CI_UID} -g ${CI_GID} -s /bin/bash ${CI_USER}

# Diretórios de SDK, tmp e GEM_HOME com permissão pro usuário android
RUN mkdir -p ${ANDROID_SDK_ROOT} /tmp/android /usr/local/bundle && \
    chown -R ${CI_USER}:${CI_USER} ${ANDROID_SDK_ROOT} /tmp/android /usr/local/bundle

# Configura GEM_HOME/BUNDLE_* e PATH globalmente
ENV GEM_HOME=/usr/local/bundle \
    BUNDLE_PATH=/usr/local/bundle \
    BUNDLE_BIN=/usr/local/bundle/bin \
    PATH=/usr/local/bundle/bin:/opt/android-sdk/cmdline-tools/latest/bin:/opt/android-sdk/platform-tools:${PATH}

USER ${CI_USER}
WORKDIR /workspace

# Baixa e instala cmdline-tools na estrutura esperada:
# <sdk>/cmdline-tools/latest/...
RUN set -eux; \
    cd /tmp/android; \
    curl -fsSL "${CMDLINE_TOOLS_ZIP_URL}" -o cmdline-tools.zip; \
    mkdir -p ${ANDROID_SDK_ROOT}/cmdline-tools; \
    unzip -q cmdline-tools.zip -d ${ANDROID_SDK_ROOT}/cmdline-tools; \
    rm -f cmdline-tools.zip; \
    if [ -d "${ANDROID_SDK_ROOT}/cmdline-tools/cmdline-tools" ]; then \
      mv ${ANDROID_SDK_ROOT}/cmdline-tools/cmdline-tools ${ANDROID_SDK_ROOT}/cmdline-tools/latest; \
    fi

# Aceita licenças e instala componentes Android (sempre com --sdk_root)
RUN yes | ${ANDROID_SDK_ROOT}/cmdline-tools/latest/bin/sdkmanager --sdk_root=${ANDROID_SDK_ROOT} --licenses || true && \
    ${ANDROID_SDK_ROOT}/cmdline-tools/latest/bin/sdkmanager --sdk_root=${ANDROID_SDK_ROOT} --install ${ANDROID_COMPONENTS}

# Diretórios de cache do Android
RUN mkdir -p "$GRADLE_USER_HOME" /home/${CI_USER}/.android

# Fastlane (sem gem update --system)
RUN gem install bundler --no-document && \
    gem install fastlane -v ${FASTLANE_VERSION} --no-document

# ENTRYPOINT utilitário
COPY --chown=${CI_USER}:${CI_USER} entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

LABEL org.opencontainers.image.description="Imagem Android SDK + Java 21 + Fastlane para build/publish mobile" \
      org.opencontainers.image.licenses="Apache-2.0"

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["bash", "-lc", "fastlane --version && sdkmanager --list | head -n 50"]
