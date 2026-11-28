#!/usr/bin/env bash
# Thin wrapper: `dots` is the real entry point. Kept so ./install.sh and old notes keep working.
exec "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/dots" "$@"
