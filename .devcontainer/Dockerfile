FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    passwd \
    sudo \
    xz-utils \
  && rm -rf /var/lib/apt/lists/* \
  && if id -u ubuntu >/dev/null 2>&1; then \
    groupmod -n alexyz ubuntu 2>/dev/null || true; \
    usermod -l alexyz -d /home/alexyz -m -s /bin/bash ubuntu; \
  else \
    groupadd --gid 1000 alexyz; \
    useradd --uid 1000 --gid 1000 --home-dir /home/alexyz --create-home --shell /bin/bash alexyz; \
  fi \
  && user_group="$(id -gn alexyz)" \
  && install -d -m 0755 -o alexyz -g "$user_group" /nix /home/alexyz \
  && install -d -m 0755 /etc/sudoers.d \
  && printf 'alexyz ALL=(root) NOPASSWD:ALL\n' >/etc/sudoers.d/alexyz \
  && chmod 0440 /etc/sudoers.d/alexyz \
  && visudo -cf /etc/sudoers.d/alexyz \
  && if getent group sudo >/dev/null 2>&1; then usermod -aG sudo alexyz; fi \
  && install -d -m 0755 /etc/nix \
  && printf 'experimental-features = nix-command flakes\nbuild-users-group =\n' >/etc/nix/nix.conf

USER alexyz
