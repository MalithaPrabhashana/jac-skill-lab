import { stringParam, Tool } from "../chain/tool";
import { Config } from "../config";

export const SEARCH_PEOPLE_DESCRIPTION = "Find the names of the people in the user's network who have a skill.";

export type Fetcher = (url: string, init: { headers: Record<string, string> }) => Promise<Response>;

// Calls back into the Python server, which owns the data, for one user's people.
export function searchPeopleTool(config: Config, ownerId: string, fetcher: Fetcher = fetch): Tool {
  return {
    spec: {
      name: "search_people",
      description: SEARCH_PEOPLE_DESCRIPTION,
      parameters: stringParam("skill", "The skill to look for."),
    },
    async call(args) {
      const skill = String(args.skill ?? "");
      const url = `${config.apiInternalUrl}/internal/people/search?skill=${encodeURIComponent(skill)}`;
      const resp = await fetcher(url, {
        headers: { "X-Internal-Token": config.internalToken, "X-Owner-Id": ownerId },
      });
      if (!resp.ok) throw new Error(`search_people failed: ${resp.status}`);
      const data = (await resp.json()) as { names: string[] };
      return data.names;
    },
  };
}
