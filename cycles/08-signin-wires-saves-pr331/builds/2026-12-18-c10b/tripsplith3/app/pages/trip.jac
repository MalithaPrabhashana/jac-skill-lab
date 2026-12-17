"""A trip's page: its members and invite code, who owes whom, the expenses and payments newest first, and forms to add one."""

import from "@jac/runtime" { RemoteError, signed_in_account }

def:pub page(id: str) -> JsxPage;
