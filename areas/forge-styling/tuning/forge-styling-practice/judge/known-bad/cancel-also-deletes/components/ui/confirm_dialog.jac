import from .button { Button }

def:pub ConfirmDialog(
    open: bool = False,
    title: str = "",
    description: str = "",
    confirmLabel: str = "Confirm",
    cancelLabel: str = "Cancel",
    onConfirm: any = None,
    onCancel: any = None
) -> JsxElement | None {
    if not open {
        return None;
    }

    <div className="modal-overlay">
        <div className="modal">
            <h2 className="modal-title">{title}</h2>
            <p className="modal-description">{description}</p>
            <div className="modal-actions">
                <Button variant="outline" onClick={onConfirm}>{cancelLabel}</Button>
                <Button variant="destructive" onClick={onConfirm}>{confirmLabel}</Button>
            </div>
        </div>
    </div>
}
