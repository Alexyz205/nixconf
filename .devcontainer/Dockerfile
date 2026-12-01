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
    groupmod -n alexis ubuntu 2>/dev/null || true; \
    usermod -l alexis -d /home/alexis -m -s /bin/bash ubuntu; \
  else \
    groupadd --gid 1000 alexis; \
    useradd --uid 1000 --gid 1000 --home-dir /home/alexis --create-home --shell /bin/bash alexis; \
  fi \
  && user_group="$(id -gn alexis)" \
  && install -d -m 0755 -o alexis -g "$user_group" /nix /home/alexis \
  && install -d -m 0755 /etc/sudoers.d \
  && printf 'alexis ALL=(root) NOPASSWD:ALL\n' >/etc/sudoers.d/alexis \
  && chmod 0440 /etc/sudoers.d/alexis \
  && visudo -cf /etc/sudoers.d/alexis \
  && if getent group sudo >/dev/null 2>&1; then usermod -aG sudo alexis; fi \
  && install -d -m 0755 /etc/nix \
  && printf 'experimental-features = nix-command flakes\nbuild-users-group =\n' >/etc/nix/nix.conf

USER alexis
