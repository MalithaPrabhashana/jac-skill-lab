import { stringParam, Tool } from "../chain/tool";
import { Config } from "../config";

export const NEEDS_FIRST_DESCRIPTION = "List the names of the topics that must be learned right before a topic.";

export type Fetcher = (url: string, init: { headers: Record<string, string> }) => Promise<Response>;

// Calls back into the Python server, which owns the data, for one user's topics.
export function needsFirstTool(config: Config, ownerId: string, fetcher: Fetcher = fetch): Tool {
  return {
    spec: {
      name: "needs_first",
      description: NEEDS_FIRST_DESCRIPTION,
      parameters: stringParam("topic", "The name of the topic."),
    },
    async call(args) {
      const topic = String(args.topic ?? "");
      const url = `${config.apiInternalUrl}/internal/topics/needs-first?topic=${encodeURIComponent(topic)}`;
      const resp = await fetcher(url, {
        headers: { "X-Internal-Token": config.internalToken, "X-Owner-Id": ownerId },
      });
      if (!resp.ok) throw new Error(`needs_first failed: ${resp.status}`);
      const data = (await resp.json()) as { names: string[] };
      return data.names;
    },
  };
}
