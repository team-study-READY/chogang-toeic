# API 명세서

> 🟡 팀 합의 전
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
| 400 | `INVALID_EMAIL_CODE` · `EXPIRED_EMAIL_CODE` | 메일의 확인 번호가 틀림(5번 틀려 못 쓰게 된 것 포함) · 번호는 맞지만 만료됨 |
| 401 | `UNAUTHENTICATED` | 로그인 안 함, 세션 끝남 |
| 401 | `LOGIN_FAILED` | 이메일이나 비밀번호가 틀림 (어느 쪽인지 알리지 않음) |
| 403 | `FORBIDDEN` | 역할이 다름, CSRF 토큰 없음 |
| 404 | `NOT_FOUND` | 없음, 남의 것 |
| 409 | `EMAIL_TAKEN` | 번호를 받은 사이에 같은 이메일로 먼저 가입함 |
| 409 | `INVALID_QUESTION_STATUS` | 지금 상태에서 할 수 없는 문제 변경 (D02) |
| 409 | `ALREADY_ANSWERED` | 이미 낸 문제에 다른 답 |
| 409 | `SET_CLOSED` | 날짜가 바뀐 세트에 새 답 |
| 409 | `REVIEW_NOT_DUE` · `REVIEW_ROUND_MISMATCH` | 복습일 전 · 회차가 지금과 다름 |
| 429 | `TOO_MANY_ATTEMPTS` | 너무 많이 실패했거나 번호를 너무 자주 청함 |

## 2. 가입·로그인

`POST /api/auth/email-codes` → 204. 요청은 `{ "email": "…" }`. 이미 가입한 이메일이어도 응답은 같다.

`POST /api/auth/signup` → 201, 로그인된 상태가 되고 응답은 `GET /api/me`와 같다.

```json
{ "name": "김토익", "email": "learner@example.com", "password": "…", "emailCode": "123456", "consentVersion": "2026-12-v1", "aiConsent": true }
```

동의 문구에는 만 18세 이상이라는 확인이 들어 있다. 화면은 체크해야만 이 요청을 보낼 수 있게 한다 (D-021). `consentVersion`이 서버의 현재 문구 버전과 다르면 400 `INVALID_INPUT`.

`POST /api/auth/login` → 200, 응답은 `GET /api/me`와 같다. 요청은 `email`, `password`.

`POST /api/auth/logout` → 204

`POST /api/auth/password-resets` → 204. 요청은 `email`. 없는 이메일이어도 응답은 같다.

`PUT /api/auth/password-resets` → 204. 요청은 `email`, `emailCode`, `newPassword`. 그 계정의 세션을 모두 끊으므로 다시 로그인한다.

`GET /api/me` → 200

```json
{
  "name": "김토익",
  "role": "LEARNER",
  "aiConsent": true,
  "goal": { "targetScore": 700, "examDate": "2027-02-28", "dailyCount": null },
  "today": "2027-01-13",
  "demo": false
}
```

`role`은 `LEARNER`, `CONTENT_ADMIN`, `OPS_ADMIN` 🟡. 목표를 정하기 전과 관리자는 `goal`이 `null`이다. `targetScore`와 `examDate`는 건너뛰면 `null`이다.

`PUT /api/me/goal` → 200, 응답은 `GET /api/me`와 같다. 셋 다 `null`이 될 수 있다. `dailyCount`는 직접 고를 때만 10·20·30을 넣고, `null`이면 학습 계획이 정한다.

```json
{ "targetScore": 700, "examDate": null, "dailyCount": null }
```

`PUT /api/me/ai-consent` → 200, 응답은 `GET /api/me`와 같다. 요청은 `{ "aiConsent": false }`.

## 3. 오늘의 학습

`POST /api/study/today` → 200. 요청 본문은 없다. 여러 번 불러도 같은 세트를 준다.

```json
{
  "date": "2027-01-13",
  "requestedCount": 20,
  "pickedBy": "AI",
  "weakTypes": [
    { "part": 5, "type": "전치사", "solved": 10, "correct": 4, "picked": 10 }
  ],
  "items": [
    {
      "itemId": 101,
      "part": 5,
      "group": null,
      "sentence": "The meeting will be held ------- Friday.",
      "choices": { "A": "on", "B": "in", "C": "at", "D": "of" },
      "result": null
    }
  ]
}
```

- `items`는 풀 순서대로다. `result`가 `null`인 첫 문제부터 이어 푼다. 이미 푼 문제의 `result`에는 아래 답 제출의 응답이 그대로 들어간다.
- **`result`가 `null`인 문제에는 정답, 해설, 해석, 유형을 넣지 않는다.** 유형도 힌트가 될 수 있다.
- `pickedBy`는 유형 구성을 누가 정했는지다: `AI`, `RULE`, `FREE`(자유 학습). `AI`일 때만 화면에 "AI가 구성한 학습"이라고 쓴다.
- `weakTypes`가 비어 있으면 아직 약한 유형을 찾는 중이거나 약한 유형이 없는 것이다. 어느 쪽인지는 `GET /api/me/progress`로 안다.
- `requestedCount`는 세트를 만들 때 정한 값이다. 나중에 하루 문제 수를 바꿔도 그대로다. 이번 주 계획의 값이고, 첫 세트는 최소 20이다.
- `choices`는 Part 2에서 3개다. `group`은 Part 5를 뺀 모든 파트에 있다(②). 모양은 그때 정하고, Part 5에서는 항상 `null`이다.
- 남은 문제가 모자라면 `items`가 `requestedCount`보다 적다. 하나도 없으면 빈 배열이다.

`POST /api/study/free` → 200. 응답은 위와 같고 `weakTypes`는 빈 배열이다. 같은 파트와 유형의 다 풀지 않은 오늘 세트가 있으면 그것을 주고, 다르면 새로 만든다. 넣을 문제가 없으면 `items`가 빈 배열이다.

```json
{ "part": 5, "type": "전치사" }
```

`type`이 `null`이면 그 파트 전체에서 고른다.

`POST /api/study/items/{itemId}/answer` → 200. 자유 학습도 같다.

```json
{ "choice": "B", "elapsedMs": 21500 }
```

```json
{
  "choice": "B",
  "correct": false,
  "answer": "A",
  "type": "전치사",
  "cause": "TRAP",
  "source": "PARTNER",
  "explanation": "요일 앞에는 on을 쓴다.",
  "translation": "회의는 금요일에 열린다.",
  "nextReviewDate": "2027-01-14"
}
```

- `elapsedMs`는 문제가 보인 때부터 걸린 시간이다. 모르면 `null`을 보낸다. 0 이하는 `null`로, 300000을 넘으면 300000으로 저장한다. 다시 보낸 요청의 시간은 버린다.
- `cause`는 `TRAP` `VOCA` `GRAMMAR` `RUSHED` `CONCEPT` `UNKNOWN`. 맞히면 `null`. 뜻은 기획안 5-5.
- 같은 답을 다시 보내면 처음 결과를 그대로 준다. 다른 답이면 409 `ALREADY_ANSWERED`. 검사 순서는 [D03](../02-planning/domains/D03_학습.md)에 있다.
- `source`는 `PARTNER`(협력 학원) 또는 `AI`(AI가 만들고 강사가 확인, ②).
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
{ "round": 2, "choice": "A", "elapsedMs": 9800 }
```

- 응답은 3장의 답 제출과 같고 `cause`만 항상 `null`이다. 7일 뒤 복습까지 맞혀 끝나면 `nextReviewDate`가 `null`이다.
- 같은 `round`에 같은 답을 다시 보내면 처음 결과를 주고, 다른 답이면 409 `ALREADY_ANSWERED`. `round`가 지금과 다르거나 이미 끝난 복습이면 409 `REVIEW_ROUND_MISMATCH`.

## 5. 내 학습 현황과 AI 분석

`GET /api/me/progress` → 200

```json
{
  "types": [
    { "part": 5, "type": "전치사", "solved": 10, "correct": 4, "accuracy": 40, "change": -10, "weak": true },
    { "part": 5, "type": "시제", "solved": 3, "correct": 2, "accuracy": null, "change": null, "weak": false }
  ],
  "minSolved": 5,
  "levels": [ { "part": 5, "level": 3 } ],
  "causes": [ { "cause": "TRAP", "count": 4 }, { "cause": "RUSHED", "count": 2 } ],
  "solvedThisWeek": 34,
  "studySecondsToday": 780,
  "studySecondsThisWeek": 3120,
  "studyDates": ["2027-01-11", "2027-01-12"],
  "estimatedScore": { "status": "NOT_READY", "missing": ["LC", "PART6", "PART7"], "lc": null, "rc": null, "total": null }
}
```

- `solved`와 `correct`는 최근 첫 풀이 20문제까지만 센다. `minSolved`보다 적게 푼 유형은 `accuracy`가 `null`이다.
- `change`는 지난주가 끝났을 때의 정답률과 지금의 차이(%p)다. 비교할 수 없으면 `null`.
- `causes`는 첫 풀이만 센다.
- 한 주는 월요일에 시작한다 🟡. `studyDates`는 최근 30일.
- `estimatedScore`는 ①에서 항상 `NOT_READY`다. `READY`가 되면 `lc`·`rc`·`total`에 `{ "min": 300, "max": 350 }`처럼 범위를 준다 (기획안 5-12).

`GET /api/me/analysis` → 200

```json
{
  "date": "2027-01-13",
  "status": "READY",
  "summary": "전치사에서 시간 표현을 자주 헷갈리고 있어요.",
  "points": [
    { "part": 5, "type": "전치사", "finding": "빨리 고른 문제에서 많이 틀렸어요.", "action": "빈칸 뒤의 시간 표현을 먼저 확인해 보세요.",
      "lesson": { "lessonId": 7, "title": "시간 전치사" }, "wrongAnswerIds": [91, 94] }
  ]
}
```

- `date`는 분석한 세트의 날짜다. 가장 최근 것을 주므로 오늘 것인지 화면이 확인한다.
- `status`는 `NONE`(아직 판단할 만큼 풀지 않음), `PENDING`, `READY`, `FALLBACK`. `NONE`과 `PENDING`이면 `summary`는 `null`, `points`는 빈 배열이다.
- `lesson`은 그 유형의 개념 자료이고 없으면 `null`. `wrongAnswerIds`는 분석한 세트에서 그 유형을 틀린 본인의 답 번호이고, 이미 채점한 것만 있다. 둘 다 서버가 붙인다 (D-022). 화면은 `GET /api/lessons/{lessonId}`와 `GET /api/answers/{answerId}`로 연다.
- AI가 정한 다음 구성(`next`)은 응답에 넣지 않는다. 다음 날 세트에서 보인다.
- 실패 이유는 응답에 넣지 않는다. 규칙은 [D05](../02-planning/domains/D05_AI분석.md)에 있다.

## 6. 학습 계획과 개념 자료

`GET /api/me/plan` → 200

```json
{
  "weekStart": "2027-01-11",
  "dailyCount": 20,
  "chosenByLearner": false,
  "decidedBy": "AI",
  "focusTypes": [ { "part": 5, "type": "전치사" }, { "part": 5, "type": "시제" } ],
  "wordCount": 10,
  "solvedThisWeek": 34,
  "targetThisWeek": 140,
  "comment": { "status": "READY", "message": "이번 주는 전치사와 시제에 집중해요.", "tips": [] }
}
```

- `comment.status`는 분석과 같다. `NONE`은 없다.
- `decidedBy`는 `AI` 또는 `RULE`. `PENDING`인 동안은 `RULE`의 값을 주고, `READY`가 되면 `dailyCount`, `focusTypes`, `targetThisWeek`가 바뀔 수 있다. `chosenByLearner`가 `true`면 `dailyCount`는 바뀌지 않는다.
- `solvedThisWeek`에는 자유 학습을 넣지 않는다. 5장 `progress`의 같은 이름은 모두 센 값이다.

`GET /api/lessons/today` → 200. 약한 유형의 자료가 없으면 빈 배열이다.

```json
{ "items": [ { "lessonId": 7, "part": 5, "type": "전치사", "title": "시간 전치사", "body": "…" } ] }
```

## 7. 아직 정하지 않은 것

- 비밀번호 변경, 푼 문제 다시 보기, 어휘, 관리자, 실제 성적 입력, 음원·지문 묶음의 값. 맡은 사람이 구현을 시작할 때 이 문서에 더한다.
- 이 문서의 CSRF 쿠키 방식은 스캐폴딩 때 실제로 되는지 확인한다.

## 수정 기록

| 날짜 | 바꾼 내용 | 이슈 |
| --- | --- | --- |
| 2026-12-24 | 반 코드를 없애고 이메일 확인·재설정·자유 학습 추가, `pickedBy`·`decidedBy`·`source` 추가(D-023~D-029), 분석 응답에 `lesson`·`wrongAnswerIds` 추가, 수정 기록 추가, 새 폴더 구조에 맞춤 | #10 |
| 2026-12-24 | 요구 기능을 모두 범위에 넣고, 12/31까지는 프로토타입만 만들도록 단계와 일정을 바꿈 | #8 |
| 2026-12-24 | 처음 작성 | #6 |
