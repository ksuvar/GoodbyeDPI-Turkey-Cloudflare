#!/usr/bin/env bash
# macOS karşılığı: turkey_dnsredir_alternative_superonline.cmd
# (Windows: goodbyedpi.exe --set-ttl 3 --dns-addr 1.1.1.1 ...)
#
# Tek seferlik çalıştırır. SOCKS proxy'sini 127.0.0.1:1080 olarak ve DNS'i
# Cloudflare DNS olarak ayarlar; çıkıldığında ayarlar otomatik geri alınır.

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"
run_method_oneshot alt
