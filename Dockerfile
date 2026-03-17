FROM ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive

RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        csh \
        libc6:i386 \
        libgcc-s1:i386 && \
    rm -rf /var/lib/apt/lists/*

COPY boss_files/ /boss/

RUN chmod +x /boss/BOSS

ENV BOSSdir=/boss

WORKDIR /workspace
