#!/bin/sh
# macOS bootstrap: ensure Ansible is available, then run mac-bootstrap.yml.
# Xcode CLT and Homebrew are installed here only when Ansible itself is missing;
# roles/bootstrap handles them for fully provisioned runs as well.

set -e

cd "$(dirname "$0")" || exit 1

if ! command -v ansible >/dev/null 2>&1; then
  if ! xcode-select -p >/dev/null 2>&1; then
    xcode-select --install
    echo "Finish the Xcode Command Line Tools install. Waiting..."
    until xcode-select -p >/dev/null 2>&1; do
      sleep 5
    done
  fi

  if ! command -v brew >/dev/null 2>&1 && [ ! -x /opt/homebrew/bin/brew ] && [ ! -x /usr/local/bin/brew ]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi

  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi

  brew install ansible
fi

# Comcast.sdkman tags its sudo tasks sdkman_privilege. On macOS they install no
# packages and only chown the user's own ~/.sdkman, so skip them to avoid sudo.
exec ansible-playbook mac-bootstrap.yml --skip-tags sdkman_privilege "$@"
