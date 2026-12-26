#!/usr/bin/env zsh
# AppDimens Flutter — publica o pacote que ainda não existe no pub.dev
#
# Uso:
#   ./scripts/publish_pending.sh          # valida (dry-run) o pendente
#   ./scripts/publish_pending.sh go       # publica appdimens_custom (--force)

# Autossuficiente: garante flutter/dart mesmo fora do shell interativo
[[ -d "$HOME/development/flutter/bin" ]] && export PATH="$HOME/development/flutter/bin:$PATH"

ORDER=(appdimens_custom)
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MODE="${1:-check}"
FAIL=()

for p in $ORDER; do
  echo "\n════════ $p ════════"
  if [[ "$MODE" == "go" ]]; then
    out=$(cd "$ROOT/packages/$p" && dart pub publish --force 2>&1)
    echo "$out" | grep -E "Successfully sent|Message from server" || true
    echo "$out" | grep -q "Successfully" || { FAIL+=("$p"); echo "✗ FALHOU: $p"; }
  else
    out=$(cd "$ROOT/packages/$p" && dart pub publish --dry-run 2>&1)
    echo "$out" | grep -E "Package has 0 warnings|too similar|error|Failed" | tail -1
    echo "$out" | grep -q "Package has 0 warnings." || FAIL+=("$p")
  fi
done

echo "\n──────────────────────────────"
if [[ ${#FAIL[@]} -eq 0 ]]; then
  [[ "$MODE" == "go" ]] && echo "✓ appdimens_custom publicado." \
                    || echo "✓ Pendente validado (0 warnings). Rode './scripts/publish_pending.sh go'."
else
  echo "✗ Falharam: ${FAIL[*]}"
  echo "  Se foi rate limit ('blocked'), espere a cota diária liberar e rode novamente."
  exit 1
fi
