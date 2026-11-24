import { createApp } from "./app";
import { loadConfig } from "./config";
import { logger } from "./logger";

const config = loadConfig();
createApp(config).listen(config.port, () => {
  logger.info("ai-service listening", { port: config.port, demo: !config.openaiApiKey });
});
