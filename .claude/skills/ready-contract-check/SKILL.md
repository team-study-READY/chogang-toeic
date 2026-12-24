---
name: ready-contract-check
description: API 계약을 대조한다. 백엔드 Controller·DTO·ErrorCode와 프론트 features/*/api.ts·types.ts가 서로 같은지, 풀이 전 응답에 정답·해설이 없는지 본다. 고치지 않고 어긋난 곳만 표로 보고한다. diff에 Controller·DTO·ErrorCode·api.ts·types.ts·mocks/가 있을 때, BE·FE를 처음 연결했을 때 쓴다. "API 계약 점검", "프론트랑 백 안 맞아", "필드 이름 달라"이면 이 스킬을 쓴다.
---

# API 계약 점검

**기준:** `docs/02-planning/domains/`의 API 표와 `docs/03-design/API명세서.md`(🟡). 표에 없는 필드는 백엔드의 springdoc 명세와 프론트를 대조하고, 문서와 코드가 다르면 차이를 보고한다. 응답에 들어가면 안 되는 값은 개발규칙 1장이 기준이다.

브랜치·PR 범위면 `git fetch origin` 뒤 `git diff origin/develop...HEAD --name-only`로 파일을 먼저 추린다.

## 확인 항목

- 경로, 메서드, 필드 이름·타입·필수 여부, enum 값, 날짜 형식(ISO-8601, `Asia/Seoul`)
- 상태 코드: 400 입력 / 401 로그인 / 403 역할 / 404 없음·남의 것 / 409 현재 상태와 충돌, 공통 오류 응답
- 쓰기 요청의 CSRF 토큰
- **정답 노출:** 풀이 전 문제·어휘 응답에 정답, 해설, 정답을 짐작할 키(`isCorrect` 등)가 없는지
- **개인정보:** 학습자 응답에 다른 학습자의 값, 관리자 응답에 개인별 풀이가 없는지
- 코드에만 있는 API, 프론트만 부르는 없는 API

## 출력

```markdown
## API 계약 점검 (범위: …, 읽은 브랜치: …)
| API | 항목 | 백엔드 | 프론트 | 판정 |
| --- | --- | --- | --- | --- |
판정: ✅ 일치 · ❌ 불일치(고칠 쪽) · ❓ 기준 없음 · 미검증(이유)

## 요약
- ❌ n건: 백엔드 n / 프론트 n / 결정 필요 n
- 정답 노출: 없음 / 있음(DTO:줄)
```
