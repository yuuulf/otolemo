#!/bin/zsh
# swift test を実行する。Command Line Tools だけの環境では Swift Testing の
# マクロプラグインが自動で見つからないため、プラグインの場所を明示する。
set -euo pipefail

cd "$(dirname "$0")/.."

SWIFT_ARGS=()
# 外側のサンドボックス内では SwiftPM の入れ子サンドボックスや既定の
# Clang モジュールキャッシュ書き込みが失敗するため、自動で回避する。
if ! sandbox-exec -p '(version 1)(allow default)' /usr/bin/true 2>/dev/null; then
    SWIFT_ARGS+=(--disable-sandbox)
    export CLANG_MODULE_CACHE_PATH="${CLANG_MODULE_CACHE_PATH:-${${TMPDIR:-/tmp}%/}/otolemo-clang-cache}"
fi

PLUGIN_DIR="$(xcode-select -p)/usr/lib/swift/host/plugins/testing"
if [[ -d "${PLUGIN_DIR}" ]]; then
    SWIFT_ARGS+=(-Xswiftc -plugin-path -Xswiftc "${PLUGIN_DIR}")
fi

exec swift test "${SWIFT_ARGS[@]}" "$@"
