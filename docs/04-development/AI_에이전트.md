# AI 에이전트·스킬 구성

> v0.1 (2026-12-24) · D-013 🟡 · 처음 쓰는 법은 [AI_시작하기](AI_시작하기.md), 규칙의 원본은 [ai-rules](../../.claude/rules/ai-rules.md)

이전 레포의 구성을 가져와 이 앱의 기준으로 고쳤다. 에이전트는 **읽기 전용 점검**만 하고, 절차의 원본은 스킬 하나에만 둔다.

| 이름 | 종류 | 언제 | 하는 일 |
| --- | --- | --- | --- |
| `ready-issue-splitter` | 스킬 (`/`로만) | 기획안 Must를 이슈로 나눌 때 | BE·FE 짝 이슈 초안 |
| `ready-issue-coder` | 스킬 | 이슈 구현, 버그 | 분석 → 계획 → **승인 대기** → 구현 → 검증 → 보고 |
| `ready-contract-checker` | 에이전트 + 스킬 `ready-contract-check` | Controller·DTO·`api.ts`가 바뀜 | BE ↔ FE 대조, 정답 노출 확인 |
| `ready-pr-reviewer` | 에이전트 + 스킬 `ready-pr-review` | L2·L3 PR 전 필수 | 규칙·결정과 대조, 지적과 빠진 테스트 |
| `ready-release-check` | 스킬 | 시연·릴리스 전 | Go / 조건부 / No-go 근거 |

- 공동 스킬은 PR로만 고치고 이름을 `ready-`로 시작한다. 개인 스킬은 `~/.claude/skills/`에 두고 그 이름을 쓰지 않는다.
- 쓴 스킬·에이전트는 PR 「AI 사용」에 적는다. 1차 시연 뒤 한 번도 쓰지 않은 것은 지운다.

**이전 레포와 달라진 것**

| 뺀 점검 | 더한 점검 |
| --- | --- |
| 학원별 격리, STOMP·푸시, 1:1 대화, AI에 보내는 값, AI 한도 | 풀이 전 정답 노출, 공개 레포에 실제 문제·메일 내용, "AI 분석" 같은 사실과 다른 문구 |
