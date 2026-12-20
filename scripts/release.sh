#!/usr/bin/env bash
# Assemble flat GitHub Release assets, leaving the original manifest paths intact.
set -euo pipefail

mkdir -p dist/release
cp happ-routing.json dist/release/routing-policy.json
cp dist/{geoip.dat,geosite.dat,happ-routing.json,happ-import-link.txt,manifest.json,mihomo-rules.yaml} dist/release/
cp dist/mihomo/{direct,proxy}-{domains,ips}.mrs dist/release/
cp LICENSE NOTICE sources.json README.md dist/
cp -R licenses dist/
cd dist
tar -czf release/sources.tar.gz sources sources.json licenses LICENSE NOTICE README.md mihomo/*.txt

cd release
for asset in *.dat *.mrs; do
    case "$asset" in
        *.dat) config=happ-routing.json ;;
        *.mrs) config=mihomo-rules.yaml ;;
    esac
    grep -Fq "https://github.com/kemko/happ-routing/releases/latest/download/$asset" "$config" || {
        echo "Missing release URL for $asset in $config" >&2
        exit 1
    }
done
sha256sum *.dat *.mrs *.json *.yaml *.txt sources.tar.gz > SHA256SUMS
sha256sum -c SHA256SUMS
