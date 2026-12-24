#!/usr/bin/env bash
# 모든 워크플로의 권한을 검사한다 (차곡 workflow-permissions.sh를 READY에 맞게).
# 막는 것: 최상위 permissions 없음, write-all·read-all 통째 권한(따옴표·주석 표기 포함), pull_request_target(아예 금지).
# 알리는 것(경고): GITHUB_TOKEN 밖의 secrets.* 사용 — 필요한 작업에만 쓰는지 리뷰에서 본다.
set -uo pipefail
fail=0
Q="[\"']?"
for f in .github/workflows/*.yml .github/workflows/*.yaml; do
  [ -f "$f" ] || continue
  grep -Eq '^permissions:' "$f" || { echo "::error file=$f::최상위 permissions: 가 없습니다 (기본 contents: read)."; fail=1; }
  if grep -Eq "^[[:space:]]*permissions:[[:space:]]*${Q}(write-all|read-all)${Q}[[:space:]]*(#.*)?$" "$f"; then
    echo "::error file=$f::permissions 를 통째(write-all·read-all)로 주었습니다. 필요한 권한만 적으세요."; fail=1
  fi
  grep -Eq '^[^#]*pull_request_target' "$f" && { echo "::error file=$f::pull_request_target 은 포크 PR 코드에 비밀값을 노출할 수 있어 쓰지 않습니다."; fail=1; }
  secrets=$(grep -E '^[^#]*secrets\.' "$f" | grep -oE 'secrets\.[A-Za-z0-9_]+' | grep -vx 'secrets\.GITHUB_TOKEN' | sort -u | tr '\n' ' ')
  [ -n "$secrets" ] && echo "::warning file=$f::GITHUB_TOKEN 밖의 비밀값을 씁니다(이름만): ${secrets}— 필요한 작업에만 쓰는지 리뷰에서 확인하세요."
done
[ "$fail" -eq 0 ] && echo "워크플로 권한 검사 통과"
exit "$fail"
