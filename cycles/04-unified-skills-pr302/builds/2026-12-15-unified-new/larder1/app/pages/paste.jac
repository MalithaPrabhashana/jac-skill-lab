"""The paste page: AI reads a pasted recipe into a draft, which the cook reviews and corrects before it is saved."""

import from "@jac/runtime" { RemoteError, navigate }

def copy_item(x: DraftItem) -> DraftItem;

def DraftRow(
    item: DraftItem,
    options: list[UseOption],
    onChange: Callable[[DraftItem], None],
    onRemove: Callable[[], None],
) -> JsxElement;

def:pub page -> JsxPage;
