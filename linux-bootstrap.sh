#!/bin/sh
# Linux bootstrap: ensure Ansible is available, then run linux-bootstrap.yml.

set -e

cd "$(dirname "$0")" || exit 1

install_ansible_linux() {
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y ansible
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y ansible
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -Sy --noconfirm ansible
  elif command -v zypper >/dev/null 2>&1; then
    sudo zypper --non-interactive install ansible
  elif command -v pip3 >/dev/null 2>&1; then
    pip3 install --user ansible
    export PATH="${HOME}/.local/bin:${PATH}"
  else
    echo "Unable to install Ansible: no supported package manager or pip3 found." >&2
    exit 1
  fi
}

if ! command -v ansible >/dev/null 2>&1; then
  install_ansible_linux
fi

# Ensure a user-local pip install is on PATH when present.
if [ -d "${HOME}/.local/bin" ]; then
  export PATH="${HOME}/.local/bin:${PATH}"
fi

exec ansible-playbook linux-bootstrap.yml "$@"
