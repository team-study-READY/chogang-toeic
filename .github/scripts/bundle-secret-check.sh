#!/usr/bin/env bash
# 프론트 빌드 산출물에 비밀값이 들어갔는지 본다 (개발규칙 1-10).
# VITE_* 변수는 빌드 때 JS에 그대로 박혀 누구나 받아 볼 수 있다.
# 사용: bash .github/scripts/bundle-secret-check.sh frontend/dist
set -uo pipefail
DIST="${1:-frontend/dist}"; fail=0
[ -d "$DIST" ] || { echo "$DIST 없음 — 건너뜀"; exit 0; }

# 이름에 비밀을 뜻하는 말이 든 VITE_·NEXT_PUBLIC_ 변수 (값이 비어 있어도 이름이 보이면 설계를 다시 본다)
if grep -rEoh '(VITE|NEXT_PUBLIC)_[A-Z0-9_]*(PASSWORD|SECRET|TOKEN|PRIVATE|ADMIN)[A-Z0-9_]*' "$DIST" | sort -u | grep .; then
  echo "::error::위 공개 환경변수 이름이 번들에 있습니다. 비밀값은 VITE_·NEXT_PUBLIC_ 로 넘기지 않습니다."; fail=1
fi
# 비밀값 형태
patterns='-----BEGIN [A-Z ]*PRIVATE KEY-----|AKIA[0-9A-Z]{16}|sk-ant-[A-Za-z0-9_-]{20,}|gh[pousr]_[A-Za-z0-9]{36,}'
if grep -rEl -- "$patterns" "$DIST"; then
  echo "::error::위 파일에 비밀키 형태의 값이 있습니다."; fail=1
fi
[ "$fail" -eq 0 ] && echo "번들 비밀값 검사 통과"
exit "$fail"
