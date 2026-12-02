#!/usr/bin/env bash
# macOS karşılığı: service_install_dnsredir_turkey_alternative_superonline.cmd
# (Windows: goodbyedpi.exe --set-ttl 3 --dns-addr 1.1.1.1 ...)
#
# Cloudflare DNS otomatik atanır.

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"
run_method_service_install alt
