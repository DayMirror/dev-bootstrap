#!/bin/sh

# Ansible cannot install itself. On a Mac that does not have it yet, install
# just enough to launch the playbook. roles/bootstrap then installs the Xcode
# command line tools, Homebrew, the shell PATH entry, and Galaxy roles.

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

cd "$(dirname "$0")" || exit 1

# Comcast.sdkman tags its sudo tasks sdkman_privilege. On macOS they install no
# packages and only chown the user's own ~/.sdkman, so skip them to avoid sudo.
if [ "$(uname -s)" = "Darwin" ]; then
  set -- --skip-tags sdkman_privilege "$@"
fi

ansible-playbook mac-bootstrap.yml "$@"
