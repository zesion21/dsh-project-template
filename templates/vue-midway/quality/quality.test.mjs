import assert from 'node:assert/strict'
import test from 'node:test'
import { fileURLToPath } from 'node:url'
import { ESLint } from 'eslint'
import ts from 'typescript'
import { readFileSync } from 'node:fs'
import { runInNewContext } from 'node:vm'

const root = fileURLToPath(new URL('.', import.meta.url))
const eslint = new ESLint({ cwd: root, overrideConfigFile: root + 'eslint.config.mjs' })
async function lint(text, filePath) {
  const [result] = await eslint.lintText(text, { filePath })
  return result.messages.map(message => message.ruleId)
}
test('TypeScript samples', async () => {
  assert.deepEqual(await lint('export const value: unknown = 1', 'sample.ts'), [])
  const ids = await lint('var value: any; if (value == 1) {}', 'sample.ts')
  for (const id of ['no-var', 'eqeqeq', '@typescript-eslint/no-explicit-any']) assert.ok(ids.includes(id), id)
  const longFunction = 'function example() {\n' + '  void 1\n'.repeat(80) + '}'
  assert.ok((await lint(longFunction, 'sample.ts')).includes('max-lines-per-function'))
})
test('Vue scripts and styles', async () => {
  const valid = '<template><p /></template>\n<script setup lang="ts">const n = 1</script>\n<style scoped lang="less">p { color: red }</style>'
  assert.deepEqual(await lint(valid, 'sample.vue'), [])
  assert.ok((await lint(valid.replace(' scoped', ''), 'sample.vue')).includes('vue/enforce-style-attribute'))
  assert.ok((await lint(valid.replace('lang="ts"', 'lang="js"'), 'sample.vue')).includes('vue/block-lang'))
  assert.ok((await lint(valid.replace('const n = 1', 'const n: any = 1'), 'sample.vue')).includes('@typescript-eslint/no-explicit-any'))
})
test('response contract and numeric success code', () => {
  const source = readFileSync(new URL('../../../.dsh/skills/frontend/reference/response.ts', import.meta.url), 'utf8')
  const compiled = ts.transpileModule(source, { compilerOptions: { module: ts.ModuleKind.CommonJS } })
  const exports = {}
  runInNewContext(compiled.outputText, { exports })
  for (const code of [200, 0, 201, 401, 403, 500, 10000, '200']) {
    assert.equal(exports.isSuccess({ code, msg: '成功', data: null }), code === 200)
  }
  const options = ts.readConfigFile(root + 'tsconfig.base.json', ts.sys.readFile).config.compilerOptions
  const program = ts.createProgram([root + 'response.type-test.ts'], { ...options, noEmit: true, types: [] })
  const diagnostics = ts.getPreEmitDiagnostics(program)
  assert.deepEqual(diagnostics.map(item => ts.flattenDiagnosticMessageText(item.messageText, '\n')), [])
})

test('Axios aliases and interceptor ownership', async () => {
  const call = "import client from 'axios'; client.interceptors.response.use(x => x)"
  const page = 'frontend/src/views/sample.ts'
  assert.deepEqual(await lint(call, page), ['project/axios-default'])
  assert.deepEqual(await lint(call, 'frontend/src/http/index.ts'), [])
  assert.deepEqual(await lint("import client from 'axios'; client.create()", page), ['project/axios-default'])
  assert.deepEqual(await lint('const client = { create() {} }; client.create()', page), [])
  assert.deepEqual(await lint(call, 'backend/src/sample.ts'), [])
})
