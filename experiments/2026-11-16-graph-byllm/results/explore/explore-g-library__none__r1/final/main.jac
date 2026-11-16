node Book {
    has title: str;
}

node Member {
    has name: str;
}

edge Borrowed: Member --> Book {
    has day: int;
}

obj OverdueLoan {
    has member: str;
    has title: str;
    has day: int;
}

walker ListBorrowedBooks {
    has books: list[Book] = [];

    can start with Member entry {
        visit [->:Borrowed:->];
    }

    can collect with Book entry {
        self.books.append(here);
    }
}

walker FindOverdue {
    has today: int;
    has limit: int;
    has overdue: list[OverdueLoan] = [];

    can start with Root entry {
        visit [-->[?:Member]];
    }

    can check with Member entry {
        books = [here ->:Borrowed:->];
        edges = [edge here ->:Borrowed:->];
        i = 0;
        while i < len(books) {
            bday = edges[i].day;
            if self.today - bday > self.limit {
                self.overdue.append(
                    OverdueLoan(member=here.name, title=books[i].title, day=bday)
                );
            }
            i += 1;
        }
    }
}

def books_for_member(m: Member) -> list[str] {
    w = ListBorrowedBooks();
    m spawn w;
    return [b.title for b in w.books];
}

def find_overdue(today: int, limit: int) -> list[OverdueLoan] {
    w = FindOverdue(today=today, limit=limit);
    root spawn w;
    return w.overdue;
}

def return_book(m: Member, b: Book) {
    del [edge m ->:Borrowed:-> b];
}

with entry:__main__ {
    dune = Book(title="Dune");
    hobbit = Book(title="The Hobbit");
    foundation = Book(title="Foundation");
    neuromancer = Book(title="Neuromancer");

    alice = Member(name="Alice");
    bob = Member(name="Bob");

    root ++> alice;
    root ++> bob;

    alice +>:Borrowed(day=1):+> dune;
    alice +>:Borrowed(day=20):+> hobbit;
    bob +>:Borrowed(day=15):+> foundation;
    bob +>:Borrowed(day=18):+> neuromancer;

    today = 22;
    limit = 14;

    print("=== Library System Demo ===\n");

    print(f"Books Alice currently has: {books_for_member(alice)}");
    print(f"Books Bob currently has: {books_for_member(bob)}\n");

    print(f"Overdue loans on day {today} (limit {limit} days):");
    for loan in find_overdue(today, limit) {
        days_late = today - loan.day - limit;
        print(f"  {loan.member} has '{loan.title}' since day {loan.day} ({days_late} days overdue)");
    }

    print("\nAlice returns 'Dune'...");
    return_book(alice, dune);
    print(f"Books Alice currently has: {books_for_member(alice)}");
    print(f"Remaining overdue loans: {len(find_overdue(today, limit))}");
}
