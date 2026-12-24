---
name: ready-pr-review
description: PR을 머지 전에 점검한다. PR diff·본문·CI를 개발규칙·결정기록·기획안과 대조해 심각도별 지적, 빠진 테스트, 직접 실행 확인 순서, 리뷰 코멘트 초안을 만든다. 승인·코멘트 게시·머지는 하지 않는다. "PR 리뷰", "#n 봐줘", "PR 올리기 전에 봐줘", "이 브랜치 점검"이면 이 스킬을 쓴다. 엄격 대상(로그인·권한·정답 노출·DB·개인정보·AI에 보내는 값·CI·AI 규칙)은 PR 전에 필수, 나머지는 선택이다.
---

# PR 점검

코드 규칙의 원본은 [개발규칙](../../../docs/04-development/개발규칙.md)이다. 취향보다 결함 위험이 먼저다.

## 1. 가져오기

- PR이 있으면: `gh pr view <n> --json title,body,baseRefName,headRefName,files` · `gh pr diff <n>` · `gh pr checks <n>` · `gh issue view <n>`
- PR 전이면: `git fetch origin` · `git diff origin/develop...HEAD`
- 열린 결정: `gh issue list --label decision --state open`

## 2. 검토 순서

| # | 무엇 | 기준 | 위반이면 |
| --- | --- | --- | --- |
| 0 | 형식·CI | base `develop`, 제목·이슈 연결. CI ❌가 있으면 "머지하지 않음" | blocker |
| 1 | 공개하면 안 되는 것 | 실제 문제·해설·음원, 메일·계약 내용, 비밀값, 실제 개인정보 (D-010) | blocker |
| 2 | 범위 | 기획안 4장의 지금 단계(①)·Should 밖 기능, 11장 미정을 코드로 정함, 이슈 밖 리팩터링 | blocker |
| 3 | 정답 노출 | 풀이 전 응답에 정답·해설, 프론트에서 채점 (개발규칙 1-1) | blocker |
| 4 | 본인 것만·권한 | 소유 확인 없는 id 조회, 관리자 API 역할 검사 없음, 관리자에게 개인별 풀이 (기획안 7장, D-014) | blocker |
| 5 | 로그인 | 비밀번호 평문, 요청 제한 없음, CSRF 꺼짐, 비밀번호 변경 뒤 옛 세션 유지 (개발규칙 5장) | blocker |
| 6 | 시간·기록 | `now()` 직접 호출, 첫 풀이 덮어쓰기, 다시 푼 결과를 정답률에 섞음 (D-009) | blocker |
| 7 | 쓰기 안전 | UNIQUE 없는 제출·세트 만들기, 파일 등록이 일부만 저장됨 (개발규칙 4장) | blocker |
| 8 | DB | 머지된 마이그레이션 수정, `ddl-auto`가 validate 아님, 인벤토리에 없는 개인정보 칸 | blocker |
| 9 | AI | D05 표에 없는 값을 보냄(문제 내용, 개인정보), 동의 확인 없음, AI 숫자를 그대로 씀 (D-004) → blocker. `FALLBACK`을 "AI 분석"으로 표시, 점수 상승 보장, 조건 전에 예상 점수 숫자 표시 (D-005) | major |
| 10 | 구조 | 다른 도메인의 Repository·Entity 직접 사용, Controller의 업무 규칙, 한 번만 쓰는 인터페이스·유틸 | major |
| 11 | 테스트·문서 | 경계 테스트 빠짐, 실행 기록 없는 "통과", 문서 없이 바뀐 계약 | major |
| 12 | FE | feature 간 import, 무효화 누락, `VITE_*` 비밀값, 모바일 390px에서 깨짐 | major |
| 13 | AI 표기 | AI 공동 작성자 표기, 「AI 사용」 칸 | minor |

지적마다 근거(문서 절·결정 번호)를 단다. 근거가 없으면 지적하지 않는다. 문제가 없으면 억지로 만들지 않는다.

## 3. 출력

```markdown
## 결론: 머지 가능 / 고친 뒤 다시 확인 / 머지하지 않음
한 줄 이유 (blocker 1개 이상 → 머지하지 않음, major만 → 고친 뒤 다시 확인)

## 지적
| 심각도 | 파일:줄 | 문제 | 근거 | 최소 수정 |
| --- | --- | --- | --- | --- |

## 빠진 테스트
## 직접 실행 확인 순서
## 리뷰 코멘트 초안
```

`gh pr review`·`gh pr comment`·`gh pr merge`는 실행하지 않는다.
