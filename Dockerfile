FROM i386/ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends tcsh && \
    ln -s /usr/bin/tcsh /usr/local/bin/csh && \
    rm -rf /var/lib/apt/lists/*

COPY boss_files/ /opt/boss/

RUN chmod +x /opt/boss/BOSS

ENV BOSSdir=/opt/boss

WORKDIR /workspace
