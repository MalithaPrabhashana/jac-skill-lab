import from models.book { Book }
import from models.member { Member }
import from services.catalog { Catalog }
import from services.loans { lend_book, return_book }


def print_available(catalog: Catalog) {
    titles = [b.title for b in catalog.list_available()];
    print(f"Available books: {titles}");
}

with entry:__main__ {
    catalog = Catalog();
    catalog.add_book(Book(isbn="001", title="Dune", author="Frank Herbert"));
    catalog.add_book(Book(isbn="002", title="Foundation", author="Isaac Asimov"));
    catalog.add_book(Book(isbn="003", title="Neuromancer", author="William Gibson"));
    catalog.add_book(Book(isbn="004", title="Snow Crash", author="Neal Stephenson"));

    alice = Member(id="m1", name="Alice");
    bob = Member(id="m2", name="Bob");

    print_available(catalog);

    lend_book(catalog, alice, "001");
    print(f"{alice.name} borrowed book 001");
    print_available(catalog);

    try {
        lend_book(catalog, bob, "001");
    } except ValueError as e {
        print(f"Refused loan: {str(e)}");
    }

    lend_book(catalog, alice, "002");
    lend_book(catalog, alice, "003");
    print(f"{alice.name} now has borrowed: {alice.borrowed_isbns}");

    try {
        lend_book(catalog, alice, "004");
    } except ValueError as e {
        print(f"Refused loan: {str(e)}");
    }

    return_book(catalog, alice, "001");
    print(f"{alice.name} returned book 001");
    print_available(catalog);
}
