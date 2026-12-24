# DB 설계

> 🟡 테이블 사이의 관계를 한눈에 본다. **칸과 제약의 원본은 도메인 문서의 「테이블」 표**([D01](../02-planning/domains/D01_계정.md) · [D02](../02-planning/domains/D02_콘텐츠.md) · [D03](../02-planning/domains/D03_학습.md) · [D05](../02-planning/domains/D05_AI분석.md))이고, 구현한 뒤에는 Flyway 파일이다.

## 1. ERD

```mermaid
erDiagram
  account ||--o| learning_goal : ""
  account ||--o{ study_plan : "주마다"
  account ||--o{ learner_level : "파트마다"
  account ||--o{ study_set : "오늘의 학습 하나 + 자유 학습"
  account ||--o{ answer : "첫 풀이"
  account ||--o{ review : ""
  account ||--o{ word_set : "하루 하나"
  account ||--o{ word_review : ""
  account ||--o{ ai_report : ""
  account ||--o{ official_score : "②"

  question_group |o--o{ question : "Part 5는 없음"
  question_group ||--o{ passage : "②"
  question_group ||--o{ media : "②"
  question ||--|{ question_choice : ""

  study_set ||--o{ study_item : ""
  question ||--o{ study_item : ""
  study_item ||--o| answer : ""
  question ||--o{ answer : ""
  question ||--o{ review : ""
  review ||--o{ review_answer : ""
  word_set ||--o{ word_item : ""
  word ||--o{ word_item : ""
  word ||--o{ word_review : ""
```

- `lesson`은 문제와 직접 잇지 않고 파트와 유형으로 찾는다.
- `email_code`는 가입 전에도 쓰므로 계정과 잇지 않는다.
- `ai_report`의 대상 번호는 종류에 따라 `study_set`이나 `study_plan`을 가리켜 외래 키를 걸지 않는다.

## 2. 테이블 정의

| 도메인 | 테이블 |
| --- | --- |
| D01 `account` | `account`, `email_code`, `learning_goal` |
| D02 `content` | `question`, `question_choice`, `question_group`, `passage`(②), `media`(②), `word`, `lesson` |
| D03 `learning` | `study_plan`, `learner_level`, `study_set`, `study_item`, `answer`, `review`, `review_answer`, `word_set`, `word_item`, `word_review`, `official_score`(②) |
| D05 `ai` | `ai_report` |

데이터 타입, 길이, 인덱스는 첫 마이그레이션(`V1__…sql`)을 쓸 때 정한다 ❓. 시각은 `DATETIME(6)` UTC, 문자는 `utf8mb4`로 정해져 있다 (개발규칙 4장).

## 3. 이력과 삭제

| 대상 | 방법 | 원본 |
| --- | --- | --- |
| 첫 풀이, 복습 풀이 | 고치지 않고 새 줄로 남긴다 | D-009 |
| 학습 계획 | 바꾸면 새 줄 (회차) | D03 |
| 문제 | 지우지 않고 상태를 바꾼다 (숨김, 버림) | 기획안 5-8, 5-14 |
| 탈퇴한 계정과 기록 | **실제로 지운다** | 기획안 8장 |
| 로그 | 14일 뒤 삭제 🟡 | 아키텍처 5장 |

## 수정 기록

| 날짜 | 바꾼 내용 | 이슈 |
| --- | --- | --- |
| 2026-12-24 | 처음 작성 (팀 노션 양식에 맞춤), 방향 결정(D-023~D-034) 반영 | #10 |
