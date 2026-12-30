# The toolchain that builds the audio-only ffmpeg.exe: Debian 13's mingw-w64
# cross-compiler, and the host GCC that builds configure's helpers, from a
# base image pinned by digest and packages pinned to one day of
# snapshot.debian.org, so the same compiler builds it every time.
FROM debian:trixie-20261218-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979

ARG SNAPSHOT=20261218T000000Z
RUN rm -f /etc/apt/sources.list.d/debian.sources \
 && echo "deb [check-valid-until=no] http://snapshot.debian.org/archive/debian/$SNAPSHOT trixie main" > /etc/apt/sources.list \
 && echo "deb [check-valid-until=no] http://snapshot.debian.org/archive/debian/$SNAPSHOT trixie-updates main" >> /etc/apt/sources.list \
 && echo "deb [check-valid-until=no] http://snapshot.debian.org/archive/debian-security/$SNAPSHOT trixie-security main" >> /etc/apt/sources.list \
 && apt-get -o Acquire::Retries=5 update \
 && DEBIAN_FRONTEND=noninteractive apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
      gcc libc6-dev gcc-mingw-w64-x86-64-win32 binutils-mingw-w64-x86-64 make nasm pkg-config xz-utils zip \
 && rm -rf /var/lib/apt/lists/*
