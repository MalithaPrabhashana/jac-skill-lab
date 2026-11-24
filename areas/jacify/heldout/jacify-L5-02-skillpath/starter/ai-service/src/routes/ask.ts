import { NextFunction, Request, Response, Router } from "express";
import { Config } from "../config";
import { answerQuestion } from "../features/ask";
import { ChatModel } from "../llm/chatModel";
import { Fetcher, needsFirstTool } from "../tools/needsFirst";
import { AskRequest } from "../types";

export function askRouter(model: ChatModel, config: Config, fetcher?: Fetcher): Router {
  const router = Router();
  router.post("/v1/ask", async (req: Request, res: Response, next: NextFunction) => {
    const body = req.body as AskRequest;
    try {
      const tools = [needsFirstTool(config, res.locals.ownerId as string, fetcher)];
      const answer = await answerQuestion(model, String(body?.question ?? ""), tools, config.maxToolIterations);
      res.json({ answer });
    } catch (e) {
      next(e);
    }
  });
  return router;
}
