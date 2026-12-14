import { ReferenceTracker } from '@eslint-community/eslint-utils'
import { relative, sep } from 'node:path'

const tracker = ReferenceTracker
const use = { use: { [tracker.CALL]: 'interceptor' } }
const trace = {
  axios: {
    [tracker.ESM]: true,
    default: {
      create: { [tracker.CALL]: 'instance' },
      interceptors: { request: use, response: use },
    },
  },
}

export default {
  meta: {
    type: 'problem',
    schema: [],
    messages: {
      instance: '业务请求直接使用 axios 默认实例。',
      interceptor: '在 frontend/src/http/index.ts 注册拦截器。',
    },
  },
  create(context) {
    const sourcePath = relative(context.cwd, context.filename).split(sep).join('/')
    return {
      Program(node) {
        const refs = new ReferenceTracker(context.sourceCode.getScope(node))
        for (const access of refs.iterateEsmReferences(trace)) {
          if (access.info === 'interceptor' && sourcePath === 'frontend/src/http/index.ts') continue
          context.report({ node: access.node, messageId: access.info })
        }
      },
    }
  },
}
