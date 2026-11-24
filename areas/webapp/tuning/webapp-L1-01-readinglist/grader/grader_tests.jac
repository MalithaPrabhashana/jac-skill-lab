import from books { Book, add_book, list_books, finish_book }

test "add returns the new book" {
    b = add_book("Dune");
    assert b is not None;
    if b is not None {
        assert b.title == "Dune";
        assert b.done == False;
    }
}

test "add trims the title" {
    b = add_book("  Emma  ");
    assert b is not None;
    assert [x.title for x in list_books()] == ["Emma"];
}

test "blank title is rejected" {
    assert add_book("") is None;
    assert add_book("   ") is None;
    assert len(list_books()) == 0;
}

test "duplicate title is rejected case-insensitively" {
    add_book("Dune");
    assert add_book("dune") is None;
    assert add_book(" DUNE ") is None;
    assert len(list_books()) == 1;
}

test "list keeps the order added" {
    add_book("A");
    add_book("B");
    add_book("C");
    assert [x.title for x in list_books()] == ["A", "B", "C"];
}

test "finish marks the book done" {
    add_book("Dune");
    add_book("Emma");
    assert finish_book("Dune") == True;
    done = {x.title: x.done for x in list_books()};
    assert done["Dune"] == True;
    assert done["Emma"] == False;
}

test "finish matches case-insensitively" {
    add_book("Dune");
    assert finish_book("dUNE") == True;
    assert list_books()[0].done == True;
}

test "finish of a missing book is false" {
    add_book("Dune");
    assert finish_book("Emma") == False;
    assert list_books()[0].done == False;
}
