import { readFileSync } from 'node:fs'

const title = readFileSync(0, 'utf8').replace(/^\uFEFF/, '').split(/\r?\n/, 1)[0]
if (!/^[a-z][a-z0-9-]*(?:\([^()\r\n]+\))?: \S.*$/u.test(title)) {
  console.error('提交标题应使用 <type>(<scope>): <subject>，scope 可省略。')
  process.exitCode = 1
}
