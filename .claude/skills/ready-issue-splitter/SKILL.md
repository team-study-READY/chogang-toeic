---
name: ready-issue-splitter
description: 기획안의 기능(4장 Must)을 GitHub 이슈 초안으로 쪼갠다. 백엔드 도메인 하나 또는 화면 하나를 본체로, BE·FE 짝 이슈와 선행 관계, 라벨까지 적는다. 이슈를 만들지는 않고 초안만 돌려준다. 사람이 /ready-issue-splitter로 부를 때만 쓴다.
disable-model-invocation: true
---

# 기획안 → 이슈 초안

1. 기획안 4장 Must만. 11장 미정은 「결정」 이슈 후보로 따로 적는다.
2. 문서에 없는 이름은 `❓(문서에 없음)`으로 두고 지어내지 않는다.
3. **이슈 하나 = 백엔드 패키지 하나([기술스택](../../../docs/01-overview/기술스택.md) 3장) 또는 화면 하나.** API와 화면은 짝 이슈로 나누고 서로 링크한다.
4. 담당은 정하지 않는다(`❓ 담당`). 기획안 10장 일정의 어느 칸인지 적는다.
5. 이미 있는 이슈를 먼저 찾는다: `gh issue list --state all --search "<기능>"`.

이슈마다 `.github/ISSUE_TEMPLATE/feature.yml` 칸 순서로:

```markdown
### feat(be): <제목>
- 라벨: feature, side:be, area:<패키지>, (엄격 대상만) risk:strict
- 기획안 근거: <장> (Must)
- 무엇을: …
- 완료 조건:
  - [ ] 성공 경로
  - [ ] 권한 · 다른 수강생 id → 404
  - [ ] (해당하면) 정답 노출 없음 · 동시 요청 · 시간 경계
- 작업 구분: 일반 / 엄격
- 이번에 하지 않는 것: …
- 선행 · 짝 이슈: … / 일정: …
```

마지막에 **순서표**(선행, 병렬로 할 수 있는 묶음), **파일 겹침표**, ❓ 목록. `gh issue create`는 실행하지 않는다.
