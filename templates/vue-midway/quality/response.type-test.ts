import type { Res } from '../../../.dsh/skills/frontend/reference/response'

const success: Res<number> = { code: 200, data: 0, msg: 'ok' }
// @ts-expect-error Payload type must match the declared contract.
const wrongData: Res<number> = { ...success, data: '0' }
// @ts-expect-error Status is numeric.
const wrongCode: Res<number> = { ...success, code: '200' }
// @ts-expect-error strictNullChecks must be enabled.
const missing: Res<number> = null
