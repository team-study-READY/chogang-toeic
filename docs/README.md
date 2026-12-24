# 문서 목차

구현에 필요한 문서만 둔다. 폴더는 영어, 문서는 한국어. 새 문서를 만들면 이 표를 고친다.

## 01-overview — 개요와 구조

| 문서 | 내용 |
| --- | --- |
| [팀소개](01-overview/팀소개.md) | 역할 |
| [기술스택](01-overview/기술스택.md) | 프론트엔드·백엔드·관측 도구와 버전, 패키지 |
| [아키텍처](01-overview/아키텍처.md) | 서버와 포트, 메트릭, 로그, 알람 |

## 02-planning — 기획과 도메인

| 문서 | 내용 |
| --- | --- |
| [토익_학습앱_기획안](02-planning/토익_학습앱_기획안.md) | 범위, 규칙, 일정, 미정 사항 (원본) |
| [도메인 목록](02-planning/domains/README.md) | 개발을 나누는 단위 |
| [D01 계정·반](02-planning/domains/D01_계정_반.md) | 백엔드 API·테이블, 프론트엔드 화면 |
| [D02 콘텐츠](02-planning/domains/D02_콘텐츠.md) | 〃 |
| [D03 학습](02-planning/domains/D03_학습.md) | 〃 |
| [D04 분석](02-planning/domains/D04_분석.md) | 〃 |
| [D05 AI 분석](02-planning/domains/D05_AI분석.md) | AI에 보내는 값, 받는 형식, 실패 처리, 화면 |

## 03-design — 설계 (스캐폴딩 때 시작)

| 문서 | 내용 또는 지금 볼 곳 |
| --- | --- |
| `ERD_DB설계서.md` | 도메인 문서의 테이블 표 |
| [API명세서](03-design/API명세서.md) | 공통 규칙과 핵심 API의 요청·응답. 나머지는 도메인 문서의 API 표, 구현한 뒤에는 springdoc |

## 04-development — 개발 규칙·기록

| 문서 | 파일 |
| --- | --- |
| 개발 규칙 | [개발규칙](04-development/개발규칙.md) |
| 결정 기록 (D-xxx) | [결정기록](04-development/결정기록.md) |
| AI로 작업하기 | [AI_시작하기](04-development/AI_시작하기.md), [AI_에이전트](04-development/AI_에이전트.md) |
| 트러블슈팅 | [트러블슈팅](04-development/트러블슈팅.md) |
| 회고·교훈 | `회고_교훈.md` (1차 시연 뒤 작성) |
