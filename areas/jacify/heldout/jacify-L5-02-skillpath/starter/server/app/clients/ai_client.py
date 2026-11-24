"""HTTP client for the AI service (ai-service/, Node + Express)."""

import logging

import httpx

from app.config import get_settings

log = logging.getLogger("skillpath.ai_client")


class AiServiceError(Exception):
    """The AI service failed or could not be reached."""


class UnparseableAnswer(Exception):
    """The model's answer could not be turned into the expected shape."""


class AiClient:
    def __init__(self, base_url: str | None = None, timeout: float | None = None,
                 transport: httpx.BaseTransport | None = None) -> None:
        settings = get_settings()
        self.base_url = (base_url or settings.ai_service_url).rstrip("/")
        self.timeout = timeout if timeout is not None else settings.ai_timeout_seconds
        self.transport = transport

    def _post(self, path: str, body: dict, owner_id: int) -> httpx.Response:
        headers = {"X-Owner-Id": str(owner_id), "X-Internal-Token": get_settings().internal_token}
        try:
            with httpx.Client(timeout=self.timeout, transport=self.transport) as http:
                return http.post(f"{self.base_url}{path}", json=body, headers=headers)
        except httpx.HTTPError as exc:
            log.warning("AI service unreachable: %s", exc)
            raise AiServiceError(str(exc)) from exc

    def plan(self, payload: dict, owner_id: int) -> dict:
        resp = self._post("/v1/plan", payload, owner_id)
        if resp.status_code == 422 and resp.json().get("error") == "output_parse_error":
            raise UnparseableAnswer(resp.text)
        if resp.status_code != 200:
            raise AiServiceError(f"/v1/plan returned {resp.status_code}: {resp.text}")
        return resp.json()

    def ask(self, question: str, owner_id: int) -> str:
        resp = self._post("/v1/ask", {"question": question}, owner_id)
        if resp.status_code != 200:
            raise AiServiceError(f"/v1/ask returned {resp.status_code}: {resp.text}")
        return str(resp.json()["answer"])


_client: AiClient | None = None


def get_ai_client() -> AiClient:
    global _client
    if _client is None:
        _client = AiClient()
    return _client
