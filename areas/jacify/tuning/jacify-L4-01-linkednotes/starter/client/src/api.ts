// Typed calls to the FastAPI server. The token lives in localStorage.

const BASE = "http://localhost:8001/api";
const TOKEN_KEY = "notes_token";

export type NoteSummary = { id: string; title: string };
export type NoteView = NoteSummary & { body: string; links_out: NoteSummary[]; backlinks: NoteSummary[] };
export type Insight = { summary: string; tags: string[] };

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

export const listNotes = () => call<NoteSummary[]>("GET", "/notes");
export const addNote = (title: string, body: string) =>
  call<NoteSummary | null>("POST", "/notes", { title, body });
export const getNote = (id: string) => call<NoteView | null>("GET", `/notes/${id}`);
export const deleteNote = (id: string) => call<boolean>("DELETE", `/notes/${id}`);
export const link = (fromId: string, toId: string) =>
  call<boolean>("POST", `/notes/${fromId}/links`, { to_id: toId });
export const related = (id: string, depth: number) =>
  call<string[]>("GET", `/notes/${id}/related?depth=${depth}`);
export const noteInsight = (id: string) => call<Insight | null>("POST", `/notes/${id}/insight`);
export const ask = async (question: string) =>
  (await call<{ answer: string }>("POST", "/ask", { question })).answer;
