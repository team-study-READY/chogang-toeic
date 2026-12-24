# AI(Claude Code)로 작업 시작하기

공동 에이전트와 스킬은 레포의 `.claude/` 안에 있다. 따로 설치하지 않는다.

## 처음 한 번

1. Claude 데스크톱 앱의 Code 탭이나 터미널 CLI를 준비한다.
2. `gh auth login`으로 GitHub CLI에 로그인한다.
3. 레포를 받고 Claude Code로 폴더를 연다. "이 폴더를 신뢰할까요?"에 허용해야 팀 설정이 적용된다.
4. 입력창에 `/`를 쳐서 `ready-`로 시작하는 스킬이 보이면 된다.

## 매번

1. 최신 `develop`을 받고 **새 세션**을 연다.
2. 이슈부터 만든다. 이슈 번호가 없는 PR은 `pr-check`가 막는다.

| 상황 | 이렇게 말한다 |
| --- | --- |
| 이슈 구현·버그 | "#12 구현해줘" |
| BE↔FE 확인 | "ready-contract-checker로 이 브랜치 점검해줘" |
| PR 올리기 전 | "ready-pr-reviewer로 점검해줘" (로그인·권한·정답 노출·DB·개인정보·AI에 보내는 값·CI·AI 규칙는 필수) |
| 기획안 → 이슈 초안 | `/ready-issue-splitter` |
| 시연·릴리스 전 | "시연 점검해줘" |

- **Claude가 묻는 것:** 커밋, push, PR·이슈 만들기와 고치기, 태그. 매번 확인받는 것이 정상이다.
- **막혀 있는 것:** `.env`·키·`private/` 읽기, `develop`·`main` 직접 push, force push, PR 승인, 보호 규칙을 건너뛰는 머지. 막히면 설정을 풀지 말고 팀에 알린다.
- **실제 문제 파일을 대화에 붙여 넣지 않는다.** AI에 보내도 되는지 아직 허락받지 않았다 ❓ (기획안 11장).
- 개인 지시는 `CLAUDE.local.md`, 개인 권한은 `.claude/settings.local.json`에 둔다. 둘 다 git에서 제외된다.

구성과 이유는 [AI_에이전트](AI_에이전트.md)에 있다.
