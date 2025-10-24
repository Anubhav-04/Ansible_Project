FROM fedora:40

ENV SSH_USER=dev \
    SSH_PORT=22

# Install OpenSSH server and sudo, clean metadata
RUN dnf -y update && \
    dnf -y install openssh-server sudo shadow-utils ca-certificates && \
    dnf clean all && rm -rf /var/cache/dnf

# Prepare sshd runtime dir and host keys
RUN mkdir -p /var/run/sshd && \
    ssh-keygen -A

# Create user with no password and passwordless sudo
RUN useradd -m -s /bin/bash "$SSH_USER" && \
    usermod -aG wheel "$SSH_USER" && \
    echo '%wheel ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/99-wheel && chmod 440 /etc/sudoers.d/99-wheel

# Harden sshd: disable password login, root login; allow pubkey auth
RUN sed -ri 's/^#?PasswordAuthentication .*/PasswordAuthentication no/' /etc/ssh/sshd_config && \
    sed -ri 's/^#?PermitRootLogin .*/PermitRootLogin no/' /etc/ssh/sshd_config && \
    sed -ri 's/^#?PubkeyAuthentication .*/PubkeyAuthentication yes/' /etc/ssh/sshd_config

# Add your SSH public key at build time (keep only .pub)
COPY id_ed25519.pub /home/${SSH_USER}/.ssh/authorized_keys
RUN chown -R ${SSH_USER}:${SSH_USER} /home/${SSH_USER}/.ssh && \
    chmod 700 /home/${SSH_USER}/.ssh && \
    chmod 600 /home/${SSH_USER}/.ssh/authorized_keys

EXPOSE 22
# Run sshd in the foreground (no systemd in the container)
CMD ["/usr/sbin/sshd","-D","-e"]
