import { NextFunction, Request, Response } from "express";
import { OutputParserException } from "../chain/outputParser";
import { logger } from "../logger";

export function errorHandler(err: unknown, _req: Request, res: Response, _next: NextFunction): void {
  if (err instanceof OutputParserException) {
    // The Python server turns this into "no plan" (null) rather than an error.
    res.status(422).json({ error: "output_parse_error", detail: err.message });
    return;
  }
  logger.error("request failed", { error: String(err) });
  res.status(502).json({ error: "model_error", detail: String(err) });
}
