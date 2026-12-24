# API 명세서

> 팀 READY · v0.1 (2026-12-24) · 🟡 팀 합의 전
> 백엔드와 프론트엔드가 **동시에 시작할 수 있도록** 공통 규칙과 핵심 API의 값만 정한다. 나머지 API는 [도메인 문서](../02-planning/domains/README.md)의 표를 보고, 구현한 뒤에는 springdoc 명세가 원본이다. 바꾸면 같은 PR에서 이 문서도 고친다.

## 1. 공통 규칙

- 주소는 `/api`로 시작하고 JSON을 쓴다(파일 등록만 `multipart/form-data`). 이름은 `camelCase`.
- 날짜는 `2027-01-13`, 시각은 `2027-01-13T09:00:00+09:00`. "오늘"은 서버가 준 날짜를 쓴다.
- 로그인은 세션 쿠키로 한다. 프론트엔드는 토큰을 저장하지 않는다.
- **CSRF:** `GET`이 아닌 요청에는 `XSRF-TOKEN` 쿠키의 값을 `X-XSRF-TOKEN` 헤더에 넣는다. 화면을 열면 `GET /api/me`를 먼저 부르고, 서버는 401일 때도 이 쿠키를 준다.
- 목록은 `?page=0&size=20`으로 부르고 `{ "items": [], "page": 0, "hasNext": false }`로 받는다. `size`는 최대 50.

**오류 응답**

```json
{ "code": "ALREADY_ANSWERED", "message": "이미 답을 낸 문제예요.", "fields": [] }
```

`fields`는 400에서만 채운다: `[{ "name": "email", "message": "이메일 형식이 아니에요." }]`. 화면은 `message`가 아니라 `code`로 동작을 나눈다.

| 상태 | `code` | 언제 |
| --- | --- | --- |
| 400 | `INVALID_INPUT` | 값이 틀림 |
| 400 | `INVALID_CLASS_CODE` · `EXPIRED_CLASS_CODE` | 가입할 때 반 코드가 틀림 · 만료됨 |
| 401 | `UNAUTHENTICATED` | 로그인 안 함, 세션 끝남 |
| 401 | `LOGIN_FAILED` | 이메일이나 비밀번호가 틀림 (어느 쪽인지 알리지 않음) |
| 403 | `FORBIDDEN` | 역할이 다름, CSRF 토큰 없음 |
| 403 | `PASSWORD_CHANGE_REQUIRED` | 임시 비밀번호로 로그인한 상태. `GET /api/me`, 비밀번호 변경, 로그아웃만 된다 |
| 404 | `NOT_FOUND` | 없음, 남의 것 |
| 409 | `EMAIL_TAKEN` | 이미 가입한 이메일 |
| 409 | `ALREADY_ANSWERED` | 이미 낸 문제에 다른 답 |
| 409 | `SET_CLOSED` | 날짜가 바뀐 세트에 새 답 |
| 409 | `REVIEW_NOT_DUE` · `REVIEW_ROUND_MISMATCH` | 복습일 전 · 회차가 지금과 다름 |
| 429 | `TOO_MANY_ATTEMPTS` | 너무 많이 실패함 |

## 2. 가입·로그인

`POST /api/auth/signup` → 201, 로그인된 상태가 되고 응답은 `GET /api/me`와 같다.

```json
{ "name": "김토익", "email": "learner@example.com", "password": "…", "classCode": "…", "consentVersion": "2026-12-v1" }
```

`consentVersion`이 서버의 현재 문구 버전과 다르면 400 `INVALID_INPUT`.

`POST /api/auth/login` → 200, 응답은 `GET /api/me`와 같다. 요청은 `email`, `password`.

`POST /api/auth/logout` → 204

`GET /api/me` → 200

```json
{
  "name": "김토익",
  "role": "LEARNER",
  "passwordChangeRequired": false,
  "goal": { "targetScore": 800, "examDate": "2027-02-28", "dailyCount": 10 },
  "today": "2027-01-13",
  "demo": false
}
```

`role`은 `LEARNER` 또는 `ADMIN`. 목표를 정하기 전과 관리자는 `goal`이 `null`이다. `targetScore`와 `examDate`는 건너뛰면 `null`이다.

`PUT /api/me/goal` → 200, 응답은 `GET /api/me`와 같다. `dailyCount`는 10·20·30, 나머지는 `null`이 될 수 있다.

```json
{ "targetScore": 800, "examDate": null, "dailyCount": 10 }
```

## 3. 오늘의 학습

`POST /api/study/today` → 200. 요청 본문은 없다. 여러 번 불러도 같은 세트를 준다.

```json
{
  "date": "2027-01-13",
  "requestedCount": 10,
  "weakTypes": [
    { "type": "전치사", "solved": 10, "correct": 4, "picked": 5 }
  ],
  "items": [
    {
      "itemId": 101,
      "sentence": "The meeting will be held ------- Friday.",
      "choices": { "A": "on", "B": "in", "C": "at", "D": "of" },
      "result": null
    }
  ]
}
```

- `items`는 풀 순서대로다. `result`가 `null`인 첫 문제부터 이어 푼다. 이미 푼 문제의 `result`에는 아래 답 제출의 응답이 그대로 들어간다.
- **`result`가 `null`인 문제에는 정답, 해설, 해석, 유형을 넣지 않는다.** 유형도 힌트가 될 수 있다.
- `weakTypes`가 비어 있으면 아직 약한 유형을 찾는 중이거나 약한 유형이 없는 것이다. 어느 쪽인지는 `GET /api/me/progress`로 안다.
- `requestedCount`는 세트를 만들 때 정한 값이다. 나중에 하루 문제 수를 바꿔도 그대로다. 첫 세트는 최소 20이고, 목표를 정하지 않았으면 10으로 본다.
- 남은 문제가 모자라면 `items`가 `requestedCount`보다 적다. 하나도 없으면 빈 배열이다.

`POST /api/study/items/{itemId}/answer` → 200

```json
{ "choice": "B" }
```

```json
{
  "choice": "B",
  "correct": false,
  "answer": "A",
  "type": "전치사",
  "explanation": "요일 앞에는 on을 쓴다.",
  "translation": "회의는 금요일에 열린다.",
  "nextReviewDate": "2027-01-14"
}
```

- 같은 답을 다시 보내면 처음 결과를 그대로 준다. 다른 답이면 409 `ALREADY_ANSWERED`. 검사 순서는 [D03](../02-planning/domains/D03_학습.md)에 있다.
- 자료에 해석이 없으면 `translation`은 `null`. 맞힌 문제는 `nextReviewDate`가 `null`.

## 4. 오답 복습

`GET /api/reviews/today` → 200

```json
{
  "items": [
    { "reviewId": 31, "round": 2, "sentence": "…", "choices": { "A": "…", "B": "…", "C": "…", "D": "…" } }
  ]
}
```

3장과 같이 풀기 전에는 정답, 해설, 해석, 유형을 넣지 않는다.

`POST /api/reviews/{reviewId}/answer` → 200. 받은 `round`를 그대로 보낸다.

```json
{ "round": 2, "choice": "A" }
```

- 응답은 3장의 답 제출과 같다. 7일 뒤 복습까지 맞혀 끝나면 `nextReviewDate`가 `null`이다.
- 같은 `round`에 같은 답을 다시 보내면 처음 결과를 주고, 다른 답이면 409 `ALREADY_ANSWERED`. `round`가 지금과 다르거나 이미 끝난 복습이면 409 `REVIEW_ROUND_MISMATCH`.

## 5. 내 학습 현황

`GET /api/me/progress` → 200

```json
{
  "types": [
    { "type": "전치사", "solved": 10, "correct": 4, "accuracy": 40, "weak": true },
    { "type": "시제", "solved": 3, "correct": 2, "accuracy": null, "weak": false }
  ],
  "minSolved": 5,
  "solvedThisWeek": 34,
  "studyDates": ["2027-01-11", "2027-01-12"]
}
```

- `solved`와 `correct`는 최근 첫 풀이 20문제까지만 센다. `minSolved`보다 적게 푼 유형은 `accuracy`가 `null`이다.
- 한 주는 월요일에 시작한다 🟡. `studyDates`는 최근 30일.

## 6. 아직 정하지 않은 것

- 비밀번호 변경, 푼 문제 다시 보기, 어휘, 관리자 API의 값. 맡은 사람이 구현을 시작할 때 이 문서에 더한다.
- 이 문서의 CSRF 쿠키 방식은 스캐폴딩 때 실제로 되는지 확인한다.
