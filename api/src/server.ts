import { buildApp } from "./app.ts";
import { parsePort } from "./config.ts";

const port = parsePort(process.env["PORT"]);
const app = buildApp({ logger: true });

function shutdown(signal: NodeJS.Signals): void {
  app.log.info({ signal }, "shutting down");
  app.close().then(
    () => process.exit(0),
    (error: unknown) => {
      app.log.error(error);
      process.exit(1);
    },
  );
}

process.once("SIGTERM", shutdown);
process.once("SIGINT", shutdown);

try {
  await app.listen({ port, host: "0.0.0.0" });
} catch (error) {
  app.log.error(error);
  process.exit(1);
}
