FROM --platform=linux/amd64 docker.io/archlinux:latest

ARG CHEZMOI_USER
ENV CHEZMOI_USER=${CHEZMOI_USER}

RUN sed -i 's/^#\(DisableSandboxSyscalls\)/\1/' /etc/pacman.conf && \
    sed -i 's/^DownloadUser = alpm/#DownloadUser = alpm/' /etc/pacman.conf && \
    pacman -Syu --noconfirm && \
    pacman -S --noconfirm zsh chezmoi git sudo systemd

RUN useradd -m -u 1000 -G wheel -s /bin/zsh dev && \
    echo "dev ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers

RUN mkdir -p /etc/systemd/system/multi-user.target.wants && \
    printf '[Unit]\nDescription=HAPI Hub\nAfter=network.target\n\n[Service]\nType=simple\nUser=dev\nEnvironment=PATH=/home/dev/.local/bin:/usr/local/bin:/usr/bin:/bin\nExecStart=hapi hub --relay\nRestart=always\nRestartSec=5\n\n[Install]\nWantedBy=multi-user.target\n' > /etc/systemd/system/hapi-hub.service && \
    printf '[Unit]\nDescription=HAPI Runner\nAfter=network.target hapi-hub.service\n\n[Service]\nType=simple\nUser=dev\nEnvironment=PATH=/home/dev/.local/bin:/usr/local/bin:/usr/bin:/bin\nExecStart=hapi runner start --foreground\nRestart=always\nRestartSec=5\n\n[Install]\nWantedBy=multi-user.target\n' > /etc/systemd/system/hapi-runner.service && \
    ln -sf /etc/systemd/system/hapi-hub.service /etc/systemd/system/multi-user.target.wants/hapi-hub.service && \
    ln -sf /etc/systemd/system/hapi-runner.service /etc/systemd/system/multi-user.target.wants/hapi-runner.service && \
    mkdir -p /home/dev/.hapi/logs

USER dev
WORKDIR /home/dev

RUN chezmoi init --apply ${CHEZMOI_USER}

CMD ["/sbin/init"]
