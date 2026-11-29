#!/bin/sh
# Detect the OS and hand off to the platform-specific bootstrap script.

set -e

cd "$(dirname "$0")" || exit 1

os="$(uname -s)"
case "$os" in
  Darwin)
    exec ./mac-bootstrap.sh "$@"
    ;;
  Linux)
    exec ./linux-bootstrap.sh "$@"
    ;;
  *)
    echo "Unsupported platform: $os (expected macOS or Linux)" >&2
    exit 1
    ;;
esac
