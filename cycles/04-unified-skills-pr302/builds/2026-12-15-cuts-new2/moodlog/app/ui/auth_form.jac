"""The form that signs a visitor up or logs them in, by the accounts the server keeps."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def:pub AuthForm(onDone: any) -> JsxElement;
