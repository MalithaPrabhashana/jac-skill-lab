import { NextFunction, Request, Response, Router } from "express";
import { Config } from "../config";
import { rateFit } from "../features/fit";
import { ChatModel } from "../llm/chatModel";
import { FitRequest } from "../types";

export function fitRouter(model: ChatModel, config: Config): Router {
  const router = Router();
  router.post("/v1/fit", async (req: Request, res: Response, next: NextFunction) => {
    const body = req.body as FitRequest;
    if (!body?.job || !body?.person) {
      res.status(400).json({ error: "job and person are required" });
      return;
    }
    try {
      res.json(await rateFit(model, body, config.maxParseRetries));
    } catch (e) {
      next(e);
    }
  });
  return router;
}
