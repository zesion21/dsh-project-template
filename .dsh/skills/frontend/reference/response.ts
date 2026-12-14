/** 前后端共用的 JSON 响应体。 */
// eslint-disable-next-line @typescript-eslint/no-explicit-any -- 保留旧调用方省略类型参数的兼容行为。
export interface Res<T = any> {
  code: number
  msg: string
  data: T
}

/** 按接口契约判断业务成功。 */
export function isSuccess(response: Res<unknown>): boolean {
  return response.code === 200
}
