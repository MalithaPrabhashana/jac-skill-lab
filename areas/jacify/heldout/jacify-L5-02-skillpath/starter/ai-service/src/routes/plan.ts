import { NextFunction, Request, Response, Router } from "express";
import { Config } from "../config";
import { planStudy } from "../features/plan";
import { ChatModel } from "../llm/chatModel";
import { PlanRequest } from "../types";

export function planRouter(model: ChatModel, config: Config): Router {
  const router = Router();
  router.post("/v1/plan", async (req: Request, res: Response, next: NextFunction) => {
    const body = req.body as PlanRequest;
    if (!body?.topic || !Array.isArray(body?.still_to_learn)) {
      res.status(400).json({ error: "topic and still_to_learn are required" });
      return;
    }
    try {
      res.json(await planStudy(model, body, config.maxParseRetries));
    } catch (e) {
      next(e);
    }
  });
  return router;
}
