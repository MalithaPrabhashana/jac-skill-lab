import * as topicsApi from "../api/topicsApi";
import { TopicSummary } from "../api/types";

// The forms take a typed name; match it against the user's topics, ignoring case.
export async function findTopicByName(name: string): Promise<TopicSummary | undefined> {
  const wanted = name.trim().toLowerCase();
  const all = await topicsApi.listTopics();
  return all.find((t) => t.name.toLowerCase() === wanted);
}

// "math, Data ,," -> ["math", "Data"]; the server lowercases and deduplicates.
export function splitTags(raw: string): string[] {
  return raw.split(",");
}

// An empty box means 0 hours; anything that is not a whole number is sent as -1 so the server refuses it.
export function parseHours(raw: string): number {
  const clean = raw.trim();
  if (clean === "") return 0;
  return /^\d+$/.test(clean) ? Number(clean) : -1;
}
