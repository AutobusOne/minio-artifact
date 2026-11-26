# syntax=docker/dockerfile:1
FROM alpine:3.24

# Метаданные образа
LABEL maintainer="AutobusOne"
LABEL description="MinIO Client (mc) для GitHub Actions"

# Установка необходимых пакетов
RUN apk add --no-cache \
    bash \
    ca-certificates \
    tar \
    gzip

# MinIO Client: dl.min.io закрыт (410 Gone), проект minio/mc в архиве.
# Берём последний релиз из GitHub и сверяем sha256, чтобы вместо бинарника
# не подложилась страница с ошибкой или подменённый файл.
ARG MC_VERSION=RELEASE.2025-08-13T08-35-41Z
ARG MC_SHA256=01f866e9c5f9b87c2b09116fa5d7c06695b106242d829a8bb32990c00312e891
ADD --checksum=sha256:${MC_SHA256} --chmod=755 \
    https://github.com/minio/mc/releases/download/${MC_VERSION}/mc.linux-amd64.${MC_VERSION} \
    /usr/local/bin/mc
RUN mc --version

# Копируем entrypoint скрипт
COPY --chmod=755 entrypoint.sh /entrypoint.sh

# Создаем рабочую директорию
WORKDIR /github/workspace

# Точка входа
ENTRYPOINT ["/entrypoint.sh"]
