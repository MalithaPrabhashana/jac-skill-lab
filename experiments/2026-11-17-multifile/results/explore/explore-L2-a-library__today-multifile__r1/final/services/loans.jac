import from models.book { Book }
import from models.member { Member }
import from services.catalog { Catalog }

glob MAX_BOOKS_PER_MEMBER: int = 3;


def lend_book(catalog: Catalog, member: Member, isbn: str) {
    book = catalog.find_by_isbn(isbn);
    if book is None {
        raise ValueError(f"No book with isbn {isbn} exists in the catalog");
    }
    if not book.available {
        raise ValueError(f"Book '{book.title}' ({isbn}) is not available to lend");
    }
    if len(member.borrowed_isbns) >= MAX_BOOKS_PER_MEMBER {
        raise ValueError(
            f"{member.name} already has {MAX_BOOKS_PER_MEMBER} books borrowed and cannot borrow more"
        );
    }
    book.available = False;
    member.borrowed_isbns.append(isbn);
}

def return_book(catalog: Catalog, member: Member, isbn: str) {
    book = catalog.find_by_isbn(isbn);
    if book is None {
        raise ValueError(f"No book with isbn {isbn} exists in the catalog");
    }
    if isbn not in member.borrowed_isbns {
        raise ValueError(f"{member.name} has not borrowed book {isbn}");
    }
    book.available = True;
    member.borrowed_isbns.remove(isbn);
}
