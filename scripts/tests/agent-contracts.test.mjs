import assert from 'node:assert/strict'
import { mkdtempSync, writeFileSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { spawnSync } from 'node:child_process'
import test from 'node:test'

function run(path, args, input) {
  const script = fileURLToPath(new URL(path, import.meta.url))
  const result = spawnSync(process.execPath, [script, ...args], { input, encoding: 'utf8' })
  if (result.error) throw result.error
  return result.status
}

test('commit title with and without scope', () => {
  const check = title => run('../check-commit.mjs', [], title)
  assert.equal(check('feat(ui): 新增筛选\n\n正文'), 0)
  assert.equal(check('fix: 修复加载'), 0)
  for (const title of ['misc', 'fix(): 标题', 'fix: ', 'fix:   ']) assert.equal(check(title), 1)
})

test('outline depth and sources are checked even for a short outline', t => {
  const dir = mkdtempSync(join(tmpdir(), 'dsh-outline-'))
  t.after(() => rmSync(dir, { recursive: true, force: true }))
  const outline = join(dir, 'outline.md')
  const script = '../../.dsh/skills/skills-doc-writer/scripts/outline-check.mjs'
  const check = (section, flags = []) => {
    writeFileSync(outline, '# 设计\n## 数据\n### 产品\n' + section)
    return run(script, [outline, ...flags])
  }
  assert.equal(check(''), 1)
  assert.equal(check('#### 标识\n'), 1)
  const valid = '#### 标识\n<mark>【引用】《产品目录》§2.1 产品标识</mark>\n'
  assert.equal(check(valid), 0)
  assert.equal(check(valid, ['--strict-title']), 0)
})
