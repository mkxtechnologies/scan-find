export type DbResult<T> =
  | { ok: true; data: T }
  | { ok: false; message: string };

export function ok<T>(data: T): DbResult<T> {
  return { ok: true, data };
}

export function fail(message: string): DbResult<never> {
  return { ok: false, message };
}
