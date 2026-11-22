import { NextFunction, Request, Response } from "express";

// Only the Python server may call this service; it sends the shared token and the owner id.
export function internalAuth(token: string) {
  return (req: Request, res: Response, next: NextFunction): void => {
    const owner = req.header("X-Owner-Id") ?? "";
    if (req.header("X-Internal-Token") !== token || !/^\d+$/.test(owner)) {
      res.status(403).json({ error: "forbidden" });
      return;
    }
    res.locals.ownerId = owner;
    next();
  };
}
