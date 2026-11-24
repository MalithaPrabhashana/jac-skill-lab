// Settings from the environment. With no OPENAI_API_KEY the service runs in demo mode.
export interface Config {
  port: number;
  openaiApiKey: string | undefined;
  openaiBaseUrl: string;
  model: string;
  temperature: number;
  // The Python server, called back for the needs_first tool.
  apiInternalUrl: string;
  internalToken: string;
  maxParseRetries: number;
  maxToolIterations: number;
}

export function loadConfig(env: NodeJS.ProcessEnv = process.env): Config {
  return {
    port: Number(env.PORT ?? 8002),
    openaiApiKey: env.OPENAI_API_KEY || undefined,
    openaiBaseUrl: env.OPENAI_BASE_URL ?? "https://api.openai.com/v1",
    model: env.SKILLPATH_MODEL ?? "gpt-4o-mini",
    temperature: Number(env.SKILLPATH_TEMPERATURE ?? 0.3),
    apiInternalUrl: env.SKILLPATH_API_INTERNAL_URL ?? "http://localhost:8001",
    internalToken: env.SKILLPATH_INTERNAL_TOKEN ?? "internal-dev-token",
    maxParseRetries: Number(env.SKILLPATH_MAX_PARSE_RETRIES ?? 2),
    maxToolIterations: Number(env.SKILLPATH_MAX_TOOL_ITERATIONS ?? 5),
  };
}
