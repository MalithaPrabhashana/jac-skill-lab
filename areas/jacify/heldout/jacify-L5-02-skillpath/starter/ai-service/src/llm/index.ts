import { Config } from "../config";
import { logger } from "../logger";
import { ChatModel } from "./chatModel";
import { DEMO_ASK_ANSWER, DEMO_PLAN_ANSWER, DemoChatModel } from "./demoChat";
import { OpenAiChatModel } from "./openaiChat";

export type Feature = "plan" | "ask";

const DEMO_ANSWERS: Record<Feature, string> = { plan: DEMO_PLAN_ANSWER, ask: DEMO_ASK_ANSWER };

// One model per feature, so demo mode can answer each with its own canned reply.
export function createModel(feature: Feature, config: Config): ChatModel {
  if (!config.openaiApiKey) {
    logger.info("no OPENAI_API_KEY, using the demo model", { feature });
    return new DemoChatModel([DEMO_ANSWERS[feature]]);
  }
  return new OpenAiChatModel({
    apiKey: config.openaiApiKey,
    baseUrl: config.openaiBaseUrl,
    model: config.model,
    temperature: config.temperature,
  });
}
