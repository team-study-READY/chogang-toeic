// 문서 검사: 마크다운의 상대 링크가 실제 파일·제목(#앵커)을 가리키는지, 결정 번호 D-xxx가 결정기록에 있는지,
// docs/의 문서와 CONTRIBUTING이 「수정 기록」으로 끝나고 버전 표기(v0.1)가 없는지 (CONTRIBUTING 3-1).
// 사용: node scripts/check-docs.mjs [base-sha]   (Node 18+, 의존성 없음)
//   base-sha를 주면 그 뒤로 고친 문서마다 수정 기록에 새 줄이 있는지도 본다.
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, readdirSync, statSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const rel = (p) => relative(root, p).replaceAll('\\', '/');
const errors = [];
const fail = (file, line, msg) => errors.push(`${rel(file)}:${line}  ${msg}`);

const SKIP = new Set(['.git', 'node_modules', 'build', 'dist', '.gradle']);
function walk(dir, out = []) {
  for (const name of readdirSync(dir)) {
    if (SKIP.has(name)) continue;
    const p = join(dir, name);
    if (statSync(p).isDirectory()) walk(p, out);
    else if (name.endsWith('.md')) out.push(p);
  }
  return out;
}

// GitHub 방식 제목 앵커: 소문자, 문장부호 제거, 공백 → -
const slug = (h) =>
  h.trim().toLowerCase()
    .replace(/<[^>]+>/g, '')
    .replace(/[`*_~]/g, '')
    .replace(/[^\p{L}\p{N}\s-]/gu, '')
    .replace(/\s/g, '-');

const anchorCache = new Map();
function anchorsOf(file) {
  if (anchorCache.has(file)) return anchorCache.get(file);
  const set = new Set();
  const seen = new Map();
  let inCode = false;
  for (const line of readFileSync(file, 'utf8').split(/\r?\n/)) {
    if (/^\s*```/.test(line)) inCode = !inCode;
    if (inCode) continue;
    const m = line.match(/^#{1,6}\s+(.+?)\s*#*\s*$/);
    if (!m) continue;
    const base = slug(m[1]);
    const n = seen.get(base) ?? 0;
    seen.set(base, n + 1);
    set.add(n ? `${base}-${n}` : base);
  }
  anchorCache.set(file, set);
  return set;
}

// 결정기록에 정의된 D-번호
const decisionFile = join(root, 'docs/04-schedule/결정기록.md');
const decisions = existsSync(decisionFile)
  ? new Set([...readFileSync(decisionFile, 'utf8').matchAll(/^\|\s*(D-\d{3})\s*\|/gm)].map((m) => m[1]))
  : new Set();

for (const file of walk(root)) {
  const lines = readFileSync(file, 'utf8').split(/\r?\n/);
  let inCode = false;
  lines.forEach((line, i) => {
    if (/^\s*```/.test(line)) { inCode = !inCode; return; }
    if (inCode) return;
    const text = line.replace(/`[^`]*`/g, '');

    for (const m of text.matchAll(/\]\(([^)\s]+)(?:\s+"[^"]*")?\)/g)) {
      const target = m[1];
      if (/^(https?:|mailto:|tel:)/.test(target)) continue;
      const [pathPart, anchor] = target.split('#');
      const dest = pathPart ? resolve(dirname(file), decodeURIComponent(pathPart)) : file;
      if (!existsSync(dest)) { fail(file, i + 1, `링크 대상 없음: ${target}`); continue; }
      if (anchor && dest.endsWith('.md') && !anchorsOf(dest).has(decodeURIComponent(anchor).toLowerCase())) {
        fail(file, i + 1, `제목 앵커 없음: ${target}`);
      }
    }

    if (decisions.size && file !== decisionFile) {
      for (const m of text.matchAll(/\bD-(\d{3})\b/g)) {
        if (!decisions.has(m[0])) fail(file, i + 1, `결정기록에 없는 결정 번호: ${m[0]}`);
      }
    }
  });
}

// 「수정 기록」: 문서의 마지막 ## 절이고, 날짜로 시작하는 줄이 하나 이상 있어야 한다
const needsHistory = (p) => (p.startsWith('docs/') && p.endsWith('.md')) || p === 'CONTRIBUTING.md';
const stripFence = (s) => s.replace(/^\s*```[\s\S]*?^\s*```/gm, '');
// 버전 표기를 찾을 때는 인라인 코드와 링크 주소도 뺀다
const prose = (s) => stripFence(s).replace(/`[^`\n]*`/g, '').replace(/https?:\/\/[^\s)>]+/g, '');
const historyRows = (s) => {
  const last = stripFence(s.replace(/\r/g, '')).split(/^## /m).pop();
  if (!/^수정 기록\s*\n/.test(last)) return null;
  return last.split('\n').filter((l) => /^\| \d{4}-\d{2}-\d{2} \| [^|]*[^|\s][^|]* \| (-|#\d+(, #\d+)*) \|$/.test(l));
};
for (const file of walk(root).filter((f) => needsHistory(rel(f)))) {
  const text = readFileSync(file, 'utf8');
  const rows = historyRows(text);
  if (!rows?.length) fail(file, 1, '문서가 「## 수정 기록」 표로 끝나지 않음 (| 날짜 | 바꾼 내용 | #이슈 |)');
  if (/(?<![\w.])v\d+\.\d+/i.test(prose(text))) fail(file, 1, '문서에 버전 표기(v0.1 등)를 쓰지 않음. 수정 기록에 적는다');
}

const base = process.argv[2];
if (base) {
  const git = (...a) => execFileSync('git', a, { cwd: root, encoding: 'utf8', maxBuffer: 1 << 26 });
  const from = git('merge-base', base, 'HEAD').trim();
  const out = git('diff', '--name-status', '-z', '-M', '--diff-filter=MR', from, 'HEAD').split('\0');
  for (let i = 0; i < out.length - 1; ) {
    const status = out[i++];
    const before = out[i++];
    const after = status[0] === 'R' ? out[i++] : before;
    if (status === 'R100' || !needsHistory(after)) continue; // 옮기기만 한 문서는 제외
    const old = historyRows(git('show', `${from}:${before}`)) ?? [];
    const now = historyRows(git('show', `HEAD:${after}`)) ?? [];
    if (now.length <= old.length) fail(join(root, after), 1, '문서를 고쳤는데 수정 기록에 새 줄이 없음');
    if (old.some((r) => !now.includes(r))) fail(join(root, after), 1, '이미 적힌 수정 기록을 고치거나 지움');
  }
}

if (errors.length) {
  console.error(`문서 검사 실패 ${errors.length}건\n` + errors.join('\n'));
  process.exit(1);
}
console.log('문서 검사 통과');
