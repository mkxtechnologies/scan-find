/** Avoid open redirects: only same-origin relative app paths. */
export function safeAppPath(from: unknown, fallback = "/dashboard"): string {
  if (typeof from !== "string" || !from.startsWith("/") || from.startsWith("//")) {
    return fallback;
  }
  if (
    from.startsWith("/login") ||
    from.startsWith("/register") ||
    from.startsWith("/reset-password")
  ) {
    return fallback;
  }
  return from;
}
