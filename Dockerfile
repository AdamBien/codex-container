FROM amazoncorretto:25

ARG MAVEN_VERSION=3.9.11

RUN dnf install -y git tar gzip findutils procps-ng which \
    && dnf clean all \
    && curl -fsSL https://archive.apache.org/dist/maven/maven-3/${MAVEN_VERSION}/binaries/apache-maven-${MAVEN_VERSION}-bin.tar.gz \
    | tar -xz -C /opt \
    && ln -s /opt/apache-maven-${MAVEN_VERSION}/bin/mvn /usr/local/bin/mvn

ARG CODEX_VERSION=latest
ARG CODEX_CACHEBUST=0
RUN echo "cachebust=${CODEX_CACHEBUST}" \
    && release=download/rust-v${CODEX_VERSION} \
    && if [ "${CODEX_VERSION}" = latest ]; then release=latest/download; fi \
    && binary=codex-$(uname -m)-unknown-linux-musl \
    && curl -fsSL https://github.com/openai/codex/releases/${release}/${binary}.tar.gz \
    | tar -xz -C /usr/local/bin \
    && mv /usr/local/bin/${binary} /usr/local/bin/codex \
    && codex --version

ENV CODEX_HOME=/root/.codex
