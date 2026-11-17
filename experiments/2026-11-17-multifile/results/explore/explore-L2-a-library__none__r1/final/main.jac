import from models.book { Book }
import from models.member { Member }
import from services.catalog { Catalog }
import from services.loans { lend_book, return_book }

with entry:__main__ {
    catalog = Catalog();
    catalog.add_book(Book(isbn="978-0-13-468599-1", title="The Pragmatic Programmer", author="Hunt & Thomas"));
    catalog.add_book(Book(isbn="978-0-596-00712-6", title="Head First Design Patterns", author="Freeman & Freeman"));
    catalog.add_book(Book(isbn="978-0-13-235088-4", title="Clean Code", author="Robert C. Martin"));
    catalog.add_book(Book(isbn="978-1-59327-584-6", title="Eloquent JavaScript", author="Marijn Haverbeke"));

    ann = Member(id="m1", name="Ann");
    bo = Member(id="m2", name="Bo");

    print("=== Available books ===");
    for b in catalog.list_available() {
        print(f"- {b.title} ({b.isbn})");
    }

    print();
    print("=== Lending books to Ann ===");
    book = catalog.find_by_isbn("978-0-13-468599-1");
    if book {
        lend_book(book, ann);
        print(f"Lent '{book.title}' to {ann.name}.");
    }

    print();
    print("=== Returning the book ===");
    if book {
        return_book(book, ann);
        print(f"{ann.name} returned '{book.title}'.");
    }

    print();
    print("=== Lending 3 books to Bo (the max allowed) ===");
    for isbn in [
        "978-0-13-468599-1",
        "978-0-596-00712-6",
        "978-0-13-235088-4",
    ] {
        b = catalog.find_by_isbn(isbn);
        if b {
            lend_book(b, bo);
            print(f"Lent '{b.title}' to {bo.name}.");
        }
    }

    print();
    print("=== Trying to lend Bo a 4th book (should be refused) ===");
    fourth = catalog.find_by_isbn("978-1-59327-584-6");
    if fourth {
        try {
            lend_book(fourth, bo);
            print(f"Lent '{fourth.title}' to {bo.name}.");
        } except ValueError as e {
            print(f"Refused: {e}");
        }
    }

    print();
    print("=== Available books at the end ===");
    for b in catalog.list_available() {
        print(f"- {b.title} ({b.isbn})");
    }
}
