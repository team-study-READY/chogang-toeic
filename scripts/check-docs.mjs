// 문서 검사: 마크다운의 상대 링크가 실제 파일·제목(#앵커)을 가리키는지, 결정 번호 D-xxx가 결정기록에 있는지.
// 사용: node scripts/check-docs.mjs   (Node 18+, 의존성 없음)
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
const decisionFile = join(root, 'docs/04-development/결정기록.md');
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

if (errors.length) {
  console.error(`문서 검사 실패 ${errors.length}건\n` + errors.join('\n'));
  process.exit(1);
}
console.log('문서 검사 통과');
