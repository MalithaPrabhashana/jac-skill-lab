import from store {
    TicketSummary, log_ticket, list_tickets, resolve_ticket, delete_ticket
}

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
