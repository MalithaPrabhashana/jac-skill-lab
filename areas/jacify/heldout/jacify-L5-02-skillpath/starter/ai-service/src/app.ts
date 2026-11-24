import express, { Express } from "express";
import { Config } from "./config";
import { createModel } from "./llm";
import { ChatModel } from "./llm/chatModel";
import { errorHandler } from "./middleware/errors";
import { internalAuth } from "./middleware/internalAuth";
import { askRouter } from "./routes/ask";
import { planRouter } from "./routes/plan";
import { Fetcher } from "./tools/needsFirst";

export interface AppDeps {
  planModel?: ChatModel;
  askModel?: ChatModel;
  fetcher?: Fetcher;
}

export function createApp(config: Config, deps: AppDeps = {}): Express {
  const app = express();
  app.use(express.json({ limit: "256kb" }));
  app.get("/healthz", (_req, res) => {
    res.json({ ok: true, demo: !config.openaiApiKey });
  });
  app.use("/v1", internalAuth(config.internalToken));
  app.use(planRouter(deps.planModel ?? createModel("plan", config), config));
  app.use(askRouter(deps.askModel ?? createModel("ask", config), config, deps.fetcher));
  app.use(errorHandler);
  return app;
}
