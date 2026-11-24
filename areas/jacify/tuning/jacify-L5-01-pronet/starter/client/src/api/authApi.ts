import { http } from "./http";
import { TokenOut } from "./types";

export async function login(username: string, password: string): Promise<string> {
  const { data } = await http.post<TokenOut>("/auth/login", { username, password });
  return data.access_token;
}

export async function signup(username: string, password: string): Promise<string> {
  const { data } = await http.post<TokenOut>("/auth/signup", { username, password });
  return data.access_token;
}
