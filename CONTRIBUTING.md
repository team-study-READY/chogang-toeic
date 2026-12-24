# 협업 규칙

> 코드 규칙은 [개발규칙](docs/04-development/개발규칙.md), 결정은 [결정기록](docs/04-development/결정기록.md)이 원본이다. 이 문서의 브랜치·승인 규칙은 D-011·D-012 🟡.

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
3. 6장대로 승인받아 **Merge commit**으로 머지한다. `main` → `develop` 역머지는 하지 않는다.
4. 급한 수정도 `develop`에 먼저 머지한 뒤 릴리스 PR을 연다.

## 3. PR

- 템플릿을 채운다. 첫 줄은 `Closes #번호`(끝냄) 또는 `Refs #번호`(일부).
- DB·API·권한이 바뀌면 같은 PR에서 문서도 고친다. 마이그레이션이 바뀌었는데 도메인 문서(`docs/02-planning/domains/`)·`docs/03-design/`·`docs/04-development/`가 모두 그대로면 `pr-check`가 막는다.
- 리뷰어는 **동작**을 확인한다: 실패 경로, 다른 수강생, 정답 노출, 동시 요청, 시간 경계.
- ❌가 있으면 머지하지 않는다. 검사를 약하게 바꿔 통과시키지 않는다. CodeRabbit은 참고이고 승인은 사람이 한다.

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

| 역할 | 사람 (계정) |
| --- | --- |
| 주 형상관리자 | 김예린 (`paaaraaaeaaa`) |
| 대행 형상관리자, PM 부재 시 승인 대행 | 양다연 (`yang7493`) |
| 형상관리자 작업의 승인 | 최은정 (`eunjung01230`, PM) |

**자기 작업은 자기가 승인하지 않는다.**

| 작성한 사람 | 승인하는 사람 |
| --- | --- |
| 형상관리자(주·대행) | PM. 부재중이면 `develop` PR만 양다연이 대행(양다연이 작성했으면 김예린) |
| PM | 형상관리자 |
| 그 밖의 팀원 | 아무 팀원 1명. `.github/`·`.claude/`는 형상관리자 |

PM 부재로 대행하면 작성자가 PR 댓글에 부재와 대행자를 남기고, 승인하는 사람도 대행임을 적는다. `main` PR은 대행하지 않는다.

**GitHub 설정 (형상관리자, 아직 적용 전):** `develop`·`main` 모두 PR 필수, 승인 1명, 필수 검사 `docs`·`frontend`·`backend`·`pr-check`, 새 커밋이 오면 승인 무효, 대화 해결 필수, 관리자에게도 적용, force push·삭제 금지. `develop`은 Squash만, `main`은 Merge commit만.

## 7. 처음 받았을 때

```bash
git clone https://github.com/team-study-READY/chogang-toeic.git && cd chogang-toeic
git config core.quotepath false
node scripts/check-docs.mjs
```
