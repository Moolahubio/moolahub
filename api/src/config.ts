/** Port used when the platform does not set one. Cloud Run sets PORT itself. */
export const DEFAULT_PORT = 8080;

/**
 * Reads the listening port from its environment value.
 * Anything that is not a whole number from 1 to 65535 is refused, so a bad
 * setting stops the service at start instead of being guessed at.
 */
export function parsePort(value: string | undefined): number {
  if (value === undefined || value === "") {
    return DEFAULT_PORT;
  }
  if (!/^[0-9]{1,5}$/.test(value)) {
    throw new Error("PORT must be a whole number from 1 to 65535");
  }
  const port = Number(value);
  if (port < 1 || port > 65535) {
    throw new Error("PORT must be a whole number from 1 to 65535");
  }
  return port;
}
