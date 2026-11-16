node Book {
    has title: str;
}

node Member {
    has name: str;
}

edge Borrowed: Member --> Book {
    has day: int;
}

def return_book(member: Member, book: Book) {
    del [edge member ->:Borrowed:-> book];
}

walker ListMemberBooks {
    has titles: list[str] = [];

    can collect with Member entry {
        self.titles = [b.title for b in [here ->:Borrowed:->]];
        report self.titles;
    }
}

walker FindOverdueLoans {
    has today: int;
    has limit: int = 14;
    has overdue: list[str] = [];

    can on_root with Root entry {
        visit [-->[?:Member]];
    }

    can on_member with Member entry {
        books = [here ->:Borrowed:->];
        edges = [edge here ->:Borrowed:->];
        for i in range(len(books)) {
            borrowed_day = edges[i].day;
            days_out = self.today - borrowed_day;
            if days_out > self.limit {
                self.overdue.append(
                    f"{here.name}: '{books[i].title}' borrowed on day {borrowed_day} ({days_out} days ago)"
                );
            }
        }
    }

    can finish with Root exit {
        report self.overdue;
    }
}

with entry:__main__ {
    alice = Member(name="Alice");
    bob = Member(name="Bob");
    root ++> alice;
    root ++> bob;

    book1 = Book(title="Dune");
    book2 = Book(title="Foundation");
    book3 = Book(title="Neuromancer");

    alice +>:Borrowed(day=1):+> book1;
    alice +>:Borrowed(day=20):+> book2;
    bob +>:Borrowed(day=25):+> book3;

    today = 30;

    print("--- Alice's current books ---");
    alice spawn ListMemberBooks();

    print("--- Overdue loans (today=30, limit=14) ---");
    root spawn FindOverdueLoans(today=today);

    print("--- Alice returns 'Dune' ---");
    return_book(alice, book1);

    print("--- Alice's current books after return ---");
    alice spawn ListMemberBooks();

    print("--- Overdue loans after return ---");
    root spawn FindOverdueLoans(today=today);
}
