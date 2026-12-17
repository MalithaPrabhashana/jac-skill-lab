"""What the server and the pages both name: the shapes of the server's replies, and how amounts are read and written."""

obj Me {
    has user: str,
        email: str,
        name: str;
}

obj ReminderView {
    has id: str,
        text: str,
        trip: str;
}

obj TripCard {
    has id: str,
        name: str,
        currency: str,
        members: int,
        mine: int;
}

obj MemberView {
    has user: str,
        name: str,
        email: str,
        paid: int,
        owes: int,
        balance: int,
        current: bool;
}

obj ShareView {
    has user: str,
        cents: int;
}

obj ExpenseView {
    has id: str,
        what: str,
        amount: int,
        payer: str,
        when: str,
        exact: bool,
        shares: list[ShareView];
}

obj TransferView {
    has sender: str,
        receiver: str,
        cents: int;
}

obj PaymentView {
    has id: str,
        sender: str,
        receiver: str,
        amount: int,
        when: str;
}

obj TripView {
    has id: str,
        name: str,
        currency: str,
        code: str,
        me: str,
        members: list[MemberView],
        expenses: list[ExpenseView],
        payments: list[PaymentView],
        transfers: list[TransferView];
}

def money_text(cents: int) -> str;

def cents_of(text: str) -> int;
