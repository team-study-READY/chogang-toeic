# 협업 규칙

> 코드 규칙은 [개발규칙](docs/05-convention/개발규칙.md), 결정은 [결정기록](docs/04-schedule/결정기록.md)이 원본이다. 이 문서의 브랜치·승인 규칙은 D-011·D-012 🟡.

## 1. 흐름

```
이슈 → 브랜치(develop에서) → PR → develop (CI ✅ + 리뷰 1명, Squash)
                                    └ 시연·릴리스: develop → main (Merge commit)
```

- `develop`이 기본 브랜치다. `main`에는 릴리스 PR만 들어간다. 둘 다 직접 push하지 않는다.
- 작업 전에 이슈 Assignee를 자기로 지정한다. 한 PR은 한 이슈, 400줄을 넘으면 쪼갠다(생성 파일·lockfile 제외).

## 2. 이름 규칙

| 대상 | 형식 | 예 |
| --- | --- | --- |
| 브랜치 | `종류/이슈번호-영문-요약` | `feat/12-answer-submit` |
| 커밋·PR 제목 | `종류(범위): 한국어 요약 (#이슈)` | `feat(be): 문제 풀이와 채점 (#12)` |
| 종류 | `feat` `fix` `docs` `refactor` `test` `chore` `design` | |
| 범위 | `be` `fe` `docs` `ci` 또는 도메인 (`content`, `learning` …) | |

### 2-1. 브랜치

- 브랜치 하나 = PR 하나. 한 이슈를 나누면 브랜치도 따로 만든다(`feat/12-be-…`, `feat/12-fe-…`).
- **머지된 브랜치를 다시 쓰지 않는다.** 최신 `develop`에서 새로 딴다.

### 2-2. 시연·릴리스 (develop → main)

1. `ready-release-check`로 점검하고 QA가 Go/No-go를 댓글로 남긴다.
2. 형상관리자가 `develop` → `main` PR을 연다. 제목 `chore(release): <이름>`. `Closes`는 쓰지 않는다.
3. 팀원 1명의 승인을 받아 **Merge commit**으로 머지한다. `main` → `develop` 역머지는 하지 않는다.
4. 급한 수정도 `develop`에 먼저 머지한 뒤 릴리스 PR을 연다.

## 3. PR

- 템플릿을 채운다. 첫 줄은 `Closes #번호`(끝냄) 또는 `Refs #번호`(일부).
- DB·API·권한이 바뀌면 같은 PR에서 문서도 고친다. 마이그레이션이 바뀌었는데 도메인 문서(`docs/02-planning/domains/`)·`docs/03-design/`·`docs/05-convention/`이 모두 그대로면 `pr-check`가 막는다.
- 리뷰어는 **동작**을 확인한다: 실패 경로, 다른 학습자, 정답 노출, 동시 요청, 시간 경계.
- ❌가 있으면 머지하지 않는다. 검사를 약하게 바꿔 통과시키지 않는다. CodeRabbit은 참고이고 승인은 사람이 한다.

### 3-1. 문서 수정 기록 (D-020)

`docs/`의 모든 문서와 이 문서는 「수정 기록」 표로 끝난다. **고칠 때마다 표 맨 위에 한 줄을 더한다.** 한 PR에서 여러 번 고쳐도 한 줄이면 된다.

```
## 수정 기록

| 날짜 | 바꾼 내용 | 이슈 |
| --- | --- | --- |
| 2026-12-24 | 처음 작성 | #12 |
```

- 문서에 `v0.1`, `v1.0` 같은 버전을 붙이지 않는다. 언제 무엇이 바뀌었는지는 이 표로 본다.
- 누가 고쳤는지는 git에 남으므로 적지 않는다. 이미 적힌 줄은 고치거나 지우지 않는다.
- Prometheus 같은 도구의 버전은 `v` 없이 숫자만 쓴다. 되돌리기 PR(`revert-` 브랜치)은 새 줄 검사를 하지 않는다.
- `docs` 검사가 표와 버전 표기를, `pr-check`가 고친 문서마다 새 줄이 있는지를 본다.

## 4. 공개 레포에 올리지 않는 것 (D-010)

- 협력 학원의 실제 문제·해설·어휘·음원, 메일과 계약 내용, 비용, 수강생 정보. 이슈·PR·스크린샷도 같다.
- 실제 파일은 `private/`에 둔다(git 제외). `pr-check`는 파일 종류만 보고 막으므로 **내용은 사람이 확인한다.**
- 실수로 올렸으면 지우는 커밋만으로는 부족하다. 바로 형상관리자에게 알린다.

## 5. 결정과 라벨

- 문서에 없는 결정은 「결정」 이슈로 연다. 정해지면 결정기록에 `D-번호` 한 줄을 더한다.
- 라벨은 `.github/labels.yml`이 원본이다. 형상관리자가 한 번 반영한다 (Python과 PyYAML 필요).

  ```bash
  python - <<'PY'
  import subprocess, yaml
  for l in yaml.safe_load(open('.github/labels.yml', encoding='utf-8')):
      subprocess.run(['gh','label','create',l['name'],'--color',l['color'],'--description',l['description'],'--force'], check=True)
  PY
  ```

## 6. 형상관리자와 승인 (D-012)

**첫 시연까지는 작성자가 아닌 아무 팀원 1명이 승인하면 머지한다.** 자기 작업은 자기가 승인하지 않는다.

- 엄격 대상(로그인·권한·정답 노출·DB·개인정보·AI에 보내는 값·CI·AI 규칙, 전체 목록은 [ai-rules](.claude/rules/ai-rules.md))은 PR 본문에 표시하고, 리뷰어는 그 부분을 직접 실행해 본다.
- `main` 릴리스 PR은 QA의 Go를 확인한 뒤 같은 방식으로 승인한다.
- GitHub 설정, 라벨, 릴리스는 형상관리자 김예린(`paaaraaaeaaa`)이 맡고, 부재중이면 양다연(`yang7493`)이 대신한다.
- 시연 뒤에 승인 규칙을 다시 정한다. 정할 때까지는 이 규칙을 쓴다.

**GitHub 설정 (형상관리자, 아직 적용 전):** `develop`·`main` 모두 PR 필수, 승인 1명, 필수 검사 `docs`·`frontend`·`backend`·`pr-check`, 새 커밋이 오면 승인 무효, 대화 해결 필수, 관리자에게도 적용, force push·삭제 금지. `develop`은 Squash만, `main`은 Merge commit만.

## 7. 처음 받았을 때

```bash
git clone https://github.com/team-study-READY/chogang-toeic.git && cd chogang-toeic
git config core.quotepath false
node scripts/check-docs.mjs
```

## 수정 기록

| 날짜 | 바꾼 내용 | 이슈 |
| --- | --- | --- |
| 2026-12-24 | 문서 수정 기록 규칙(3-1) 추가, 방향 결정(D-023~D-034) 반영 | #10 |
| 2026-12-24 | 요구 기능을 모두 범위에 넣고, 12/31까지는 프로토타입만 만들도록 단계와 일정을 바꿈 | #8 |
| 2026-12-24 | 일정에 맞게 폴더 구조, 작업 절차, 승인 규칙을 줄임 | #4 |
| 2026-12-24 | 처음 작성 | - |
