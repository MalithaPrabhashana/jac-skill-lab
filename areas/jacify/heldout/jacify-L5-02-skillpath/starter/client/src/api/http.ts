import axios, { AxiosError } from "axios";
import { tokenStorage } from "../auth/tokenStorage";

export const http = axios.create({ baseURL: "/api", timeout: 90_000 });

// Every request carries the bearer token.
http.interceptors.request.use((config) => {
  const token = tokenStorage.get();
  if (token) config.headers.set("Authorization", `Bearer ${token}`);
  return config;
});

type UnauthorizedListener = () => void;
const listeners: UnauthorizedListener[] = [];

export function onUnauthorized(fn: UnauthorizedListener): void {
  listeners.push(fn);
}

// A 401 on anything but the auth endpoints means the session is gone.
http.interceptors.response.use(
  (resp) => resp,
  (error: AxiosError) => {
    const url = error.config?.url ?? "";
    if (error.response?.status === 401 && !url.startsWith("/auth/")) {
      tokenStorage.clear();
      listeners.forEach((fn) => fn());
    }
    return Promise.reject(error);
  },
);

export function statusOf(error: unknown): number | undefined {
  return axios.isAxiosError(error) ? error.response?.status : undefined;
}
