// Typed calls to the FastAPI server. The session token lives in localStorage.

const BASE = "http://localhost:8001/api";
const TOKEN_KEY = "contacts_token";

export type PersonSummary = { id: string; name: string };
export type PersonView = PersonSummary & { about: string; connections: PersonSummary[] };
export type Suggestion = { name: string; shared: number };
export type Brief = { headline: string; topics: string[] };

export function isLoggedIn(): boolean {
  return localStorage.getItem(TOKEN_KEY) !== null;
}

async function call<T>(method: string, path: string, body?: unknown): Promise<T> {
  const token = localStorage.getItem(TOKEN_KEY);
  const resp = await fetch(BASE + path, {
    method,
    headers: {
      "Content-Type": "application/json",
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (resp.status === 401 && token) {
    localStorage.removeItem(TOKEN_KEY);
  }
  if (!resp.ok) {
    throw new Error(`${method} ${path} failed: ${resp.status}`);
  }
  return (await resp.json()) as T;
}

async function authenticate(path: string, username: string, password: string): Promise<boolean> {
  try {
    const { token } = await call<{ token: string }>("POST", path, { username, password });
    localStorage.setItem(TOKEN_KEY, token);
    return true;
  } catch {
    return false;
  }
}

export const signup = (u: string, p: string) => authenticate("/signup", u, p);
export const login = (u: string, p: string) => authenticate("/login", u, p);

export async function logout(): Promise<void> {
  try {
    await call("POST", "/logout");
  } finally {
    localStorage.removeItem(TOKEN_KEY);
  }
}

export const listPeople = () => call<PersonSummary[]>("GET", "/people");
export const addPerson = (name: string, about: string) =>
  call<PersonSummary | null>("POST", "/people", { name, about });
export const getPerson = (id: string) => call<PersonView | null>("GET", `/people/${id}`);
export const removePerson = (id: string) => call<boolean>("DELETE", `/people/${id}`);
export const connect = (id: string, otherId: string) =>
  call<boolean>("POST", `/people/${id}/connections`, { other_id: otherId });
export const disconnect = (id: string, otherId: string) =>
  call<boolean>("DELETE", `/people/${id}/connections/${otherId}`);
export const suggestions = (id: string) => call<Suggestion[]>("GET", `/people/${id}/suggestions`);
export const introPath = (fromId: string, toId: string) =>
  call<string[]>("GET", `/people/${fromId}/path/${toId}`);
export const personBrief = (id: string) => call<Brief | null>("POST", `/people/${id}/brief`);
export const ask = async (question: string) =>
  (await call<{ answer: string }>("POST", "/ask", { question })).answer;

// The person whose name matches the typed text, ignoring case and outer spaces.
export async function findByName(text: string): Promise<PersonSummary | undefined> {
  const want = text.trim().toLowerCase();
  return (await listPeople()).find((p) => p.name.toLowerCase() === want);
}
