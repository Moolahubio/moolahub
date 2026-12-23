import Fastify, { type FastifyInstance } from "fastify";

export interface AppOptions {
  /** Structured request logging. Off in tests. */
  readonly logger: boolean;
}

/**
 * Builds the HTTP application.
 *
 * Skeleton only. It has one route, a health check for the platform. No route
 * here reads or moves money, and none may be added before Gate A passes
 * (docs/plan/execution-plan.md).
 */
export function buildApp(options: AppOptions): FastifyInstance {
  const app = Fastify({
    logger: options.logger
      ? {
          // Fastify does not log request headers by default. This keeps
          // credentials out of the logs even if a later change logs them.
          redact: {
            paths: [
              "req.headers.authorization",
              "req.headers.cookie",
              'req.headers["privy-authorization-signature"]',
            ],
            censor: "[redacted]",
          },
        }
      : false,
    bodyLimit: 64 * 1024,
  });

  app.get(
    "/healthz",
    {
      schema: {
        response: {
          200: {
            type: "object",
            properties: { status: { type: "string", const: "ok" } },
            required: ["status"],
            additionalProperties: false,
          },
        },
      },
    },
    async () => ({ status: "ok" }),
  );

  return app;
}
