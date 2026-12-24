# 코드 컨벤션 (BE)

> 🟡 팀 합의 전. 정답 노출, 권한, 시간, 저장, 보안처럼 함께 지키는 규칙은 [개발규칙](개발규칙.md)에 있다.

## 1. 패키지와 의존 방향

도메인마다 폴더 하나만 두고, 안에서는 더 나누지 않는다. DTO만 따로 모은다.

```
com.ready.toeic.learning
├─ StudyController      요청·응답만. 업무 규칙을 두지 않는다
├─ StudyService         트랜잭션과 업무 규칙
├─ StudyPicker          세트 고르기 같은 순수 함수
├─ StudySet             Entity
├─ StudySetRepository
└─ dto/                 요청·응답
```

- **다른 도메인은 그 도메인의 Service로만 부른다.** Repository와 Entity를 직접 쓰지 않는다. Service는 다른 도메인에 Entity 대신 필요한 값(record)을 준다.
- 구현이 하나뿐인 인터페이스는 만들지 않는다. 파일이 많아져 찾기 어려워지면 그때 나눈다.

| 도메인 | 부를 수 있는 도메인 |
| --- | --- |
| `account` | — |
| `content` | — |
| `ai` | — |
| `learning` | `account`, `content`, `ai` |
| `report` | `account`, `content`, `learning` |
| `global` | — |

## 2. 이름 🟡

| 대상 | 규칙 | 예 |
| --- | --- | --- |
| 클래스 | `PascalCase`, 역할을 뒤에 | `StudyController`, `StudyService` |
| 메서드·변수 | `camelCase`, 메서드는 동사로 시작 | `submitAnswer` |
| 테이블·칸 | `snake_case`, 단수 | `study_item` |
| 마이그레이션 | `V번호__소문자_설명.sql` | `V2__add_word_review.sql` |
| 테스트 | DB를 쓰면 `*DbTest` 등 (개발규칙 7장) | `AnswerRaceTest` |

## 3. DTO와 Entity

- DTO는 `record`로 만들고 `dto/`에 둔다. Entity를 응답으로 내보내지 않는다.
- **풀이 전과 채점 뒤의 응답 DTO를 따로 만든다** (개발규칙 1-1).
- 입력값은 요청 DTO에서 Bean Validation으로 검사한다.
- Entity에 공개 setter를 두지 않고 뜻이 있는 메서드로 바꾼다 🟡.

## 수정 기록

| 날짜 | 바꾼 내용 | 이슈 |
| --- | --- | --- |
| 2026-12-24 | 처음 작성 (팀 노션 양식에 맞춤) | #10 |
