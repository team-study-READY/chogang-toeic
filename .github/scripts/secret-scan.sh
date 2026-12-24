#!/usr/bin/env bash
# PR에서 새로 들어오는 비밀값·민감 파일을 막는다.
# 사용: bash .github/scripts/secret-scan.sh <base-sha> <head-sha>
# 대표적인 형태만 본다. 통과해도 "비밀값 없음"이 보장되지는 않는다.
set -uo pipefail
BASE="$1"; HEAD="$2"; fail=0

# --no-renames: 이름을 바꾸며 고친 파일도 새 파일로 보고 검사한다
files=$(git -c core.quotepath=false diff --name-only --no-renames --diff-filter=AM "$BASE...$HEAD")

# 1) 올리면 안 되는 파일
while IFS= read -r f; do
  [ -z "$f" ] && continue
  name=$(basename "$f")
  case "$name" in
    .env.example|.env.*.example) ;;
    .env|.env.*|*.pem|*.key|*.p12|*.pfx|*.jks|id_rsa|id_rsa.*|id_ed25519|id_ed25519.*|*firebase-adminsdk*.json|service-account*.json)
      echo "::error file=$f::비밀값이 담길 수 있는 파일입니다. 커밋에서 빼고 .gitignore를 확인하세요."; fail=1 ;;
  esac
done <<< "$files"

# 1-1) 협력 학원의 문제·어휘 파일은 공개 레포에 올리지 않는다 (D-010). 가짜 예시는 이름에 sample을 넣는다
while IFS= read -r f; do
  case "$f" in
    *sample*) ;;
    *.csv|*.xlsx|*.xls|*.hwp|*.hwpx|*.mp3|*.wav|*.m4a)
      echo "::error file=$f::문제·음원 자료로 보이는 파일입니다. 레포에 올리지 않습니다. 직접 만든 가짜 예시면 파일 이름에 sample을 넣으세요."; fail=1 ;;
  esac
done <<< "$files"

# 2) 추가된 줄의 비밀값 형태 (AWS · GitHub · Slack · Anthropic · 개인키 · JWT 서명키 하드코딩). Firebase 웹 apiKey는 공개 값이라 보지 않는다
patterns='-----BEGIN [A-Z ]*PRIVATE KEY-----|AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{40,}|xox[abprs]-[A-Za-z0-9-]{10,}|sk-ant-[A-Za-z0-9_-]{20,}|hooks\.slack\.com/services/T[A-Za-z0-9]+/|(jwt|JWT)[_.-]?(secret|SECRET)[[:space:]]*[:=][[:space:]]*["'"'"']?[A-Za-z0-9+/=_-]{16,}'
while IFS= read -r f; do
  [ -z "$f" ] && continue
  [ "$f" = ".github/scripts/secret-scan.sh" ] && continue
  hits=$(git diff -U0 "$BASE...$HEAD" -- "$f" | grep -E '^\+[^+]' | grep -Ec -- "$patterns" || true)
  if [ "${hits:-0}" -gt 0 ]; then
    echo "::error file=$f::비밀키·토큰 형태의 값이 추가되었습니다 (${hits}줄). 값을 지우고, 이미 push했다면 그 키를 폐기하세요."; fail=1
  fi
done <<< "$files"

# 3) 설정 파일에 비밀번호·키를 값으로 직접 적음 (환경변수 ${...}만 허용)
while IFS= read -r f; do
  case "$f" in
    *application*.yml|*application*.yaml|*application*.properties) ;;
    *) continue ;;
  esac
  bad=$(git diff -U0 "$BASE...$HEAD" -- "$f" | grep -E '^\+[^+]' \
        | grep -Ei '(password|secret|api[-_]?key|private[-_]?key)[a-z_-]*[[:space:]]*[:=][[:space:]]*[^[:space:]]' \
        | grep -Ev '[:=][[:space:]]*["'"'"']?\$\{[A-Za-z0-9_.]+\}["'"'"']?[[:space:]]*(#.*)?$' || true)
  if [ -n "$bad" ]; then
    echo "::error file=$f::비밀번호·키를 설정 파일에 직접 적었습니다. \${환경변수}로 바꾸세요."; fail=1
  fi
done <<< "$files"

[ "$fail" -eq 0 ] && echo "비밀값 검사 통과"
exit "$fail"
