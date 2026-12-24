#!/usr/bin/env bash
# DB·Flyway 규칙 검사 (개발규칙 1-8). 어기면 실패한다.
# 사용: bash .github/scripts/db-rules.sh <base-sha> <head-sha>
set -uo pipefail
BASE="$1"; HEAD="$2"; fail=0
err() { echo "::error file=$1::$2"; fail=1; }

MIG="backend/src/main/resources/db/migration/"
RES="backend/src/main/resources/"

while IFS=$'\t' read -r status path rest; do
  [ -z "${status:-}" ] && continue
  target="$path"; [[ "$status" == R* ]] && target="$rest"

  # 1) 이미 머지된 마이그레이션은 고치거나 지우거나 옮기지 않는다
  if [[ "$path" == "$MIG"* && "$path" != *.gitkeep && "$status" != A ]]; then
    err "$path" "이미 있는 마이그레이션을 고치거나 지웠습니다($status). 새 버전 파일(V번호__설명.sql)을 더하세요."
  fi
  [[ "$status" == D ]] && continue
  # 2) 이름 형식
  if [[ "$target" == "$MIG"* && "$target" != *.gitkeep ]]; then
    name="${target#$MIG}"
    [[ "$name" =~ ^V[0-9]+__[a-z0-9_]+\.sql$ ]] || err "$target" "마이그레이션 이름은 V{번호}__{소문자_설명}.sql (반복 R__·하위 폴더 금지)."
  fi
  # 3) schema.sql / data.sql 자동 실행 금지
  case "$(basename "$target")" in
    schema.sql|data.sql|schema-*.sql|data-*.sql) err "$target" "schema.sql·data.sql 자동 실행은 쓰지 않습니다. 구조는 Flyway, 시연 데이터는 backend/db/seed/." ;;
  esac
  # 4) classpath 안의 SQL은 마이그레이션만 (시드가 서버 기동 때 들어가지 않게)
  if [[ "$target" == "$RES"*.sql && "$target" != "$MIG"* ]]; then
    err "$target" "src/main/resources 안의 SQL은 db/migration만 둡니다. 시연 데이터는 backend/db/seed/."
  fi
done < <(git diff --name-status "$BASE...$HEAD")

# 5) 같은 버전 번호가 두 번 있으면 안 된다 (동시에 만든 두 PR)
if [ -d "$MIG" ]; then
  dup=$(ls "$MIG" | grep -oE '^V[0-9]+' | sort | uniq -d)
  [ -n "$dup" ] && err "$MIG" "같은 버전 번호가 둘 있습니다: $dup. develop을 합친 뒤 번호를 올리세요."
fi

# 6) JPA는 validate만
while IFS= read -r f; do
  [ -z "$f" ] && continue
  if grep -Eq 'ddl-auto' "$f" && grep -E 'ddl-auto' "$f" | grep -Evq 'ddl-auto[[:space:]]*[:=][[:space:]]*validate[[:space:]]*(#.*)?$'; then
    err "$f" "spring.jpa.hibernate.ddl-auto는 validate만 씁니다."
  fi
  if grep -Eq '^[[:space:]]*mode[[:space:]]*:[[:space:]]*(always|embedded)\b|sql\.init\.mode[[:space:]]*=[[:space:]]*(always|embedded)' "$f"; then
    err "$f" "spring.sql.init.mode는 never여야 합니다 (schema.sql·data.sql 자동 실행 금지)."
  fi
done < <(git ls-files "${RES}application*.yml" "${RES}application*.yaml" "${RES}application*.properties")

[ "$fail" -eq 0 ] && echo "DB 규칙 검사 통과"
exit "$fail"
