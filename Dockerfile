FROM amazoncorretto:25

ARG MAVEN_VERSION=3.9.11

RUN dnf install -y git tar gzip findutils procps-ng which \
    && dnf clean all \
    && curl -fsSL https://archive.apache.org/dist/maven/maven-3/${MAVEN_VERSION}/binaries/apache-maven-${MAVEN_VERSION}-bin.tar.gz \
    | tar -xz -C /opt \
    && ln -s /opt/apache-maven-${MAVEN_VERSION}/bin/mvn /usr/local/bin/mvn

ARG CODEX_VERSION=latest
ARG CODEX_CACHEBUST=0
ENV PATH="/opt/codex/bin:${PATH}"
RUN echo "cachebust=${CODEX_CACHEBUST}" \
    && release=download/rust-v${CODEX_VERSION} \
    && if [ "${CODEX_VERSION}" = latest ]; then release=latest/download; fi \
    && package=codex-package-$(uname -m)-unknown-linux-musl \
    && mkdir -p /opt/codex \
    && curl -fsSL https://github.com/openai/codex/releases/${release}/${package}.tar.gz \
    | tar -xz -C /opt/codex \
    && test -f /opt/codex/codex-package.json \
    && test -x /opt/codex/bin/codex-exec-server \
    && codex --version

ENV CODEX_HOME=/root/.codex
