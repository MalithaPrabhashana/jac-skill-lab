import * as peopleApi from "../api/peopleApi";
import { PersonSummary } from "../api/types";

// The forms take a typed name; match it against the user's people, ignoring case.
export async function findPersonByName(name: string): Promise<PersonSummary | undefined> {
  const wanted = name.trim().toLowerCase();
  const all = await peopleApi.listPeople();
  return all.find((p) => p.name.toLowerCase() === wanted);
}
