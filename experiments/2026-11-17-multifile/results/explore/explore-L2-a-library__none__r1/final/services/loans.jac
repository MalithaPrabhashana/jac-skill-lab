import from models.book { Book }
import from models.member { Member }

glob MAX_BOOKS_PER_MEMBER: int = 3;

def lend_book(book: Book, member: Member) {
    if not book.available {
        raise ValueError(f"Cannot lend '{book.title}': it is not available.");
    }
    if len(member.borrowed_isbns) >= MAX_BOOKS_PER_MEMBER {
        raise ValueError(
            f"Cannot lend to {member.name}: already has {MAX_BOOKS_PER_MEMBER} books borrowed."
        );
    }
    book.available = False;
    member.borrowed_isbns.append(book.isbn);
}

def return_book(book: Book, member: Member) {
    if book.isbn not in member.borrowed_isbns {
        raise ValueError(f"{member.name} has not borrowed '{book.title}'.");
    }
    member.borrowed_isbns.remove(book.isbn);
    book.available = True;
}
