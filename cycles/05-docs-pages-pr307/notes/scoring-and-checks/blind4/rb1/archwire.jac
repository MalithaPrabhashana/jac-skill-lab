graph layers {
    main | assistant | reader | models | book | kinds;
}

graph spaces {
    space receiptbox: native { entry main; }

    app receiptbox { run receiptbox; }
}

graph import {
    kinds ++> book { Category, Draft, category_named }
    kinds ++> reader { Draft }
    include kinds ++> book { DraftLine }
    include kinds ++> reader { Category }
    include models ++> reader { StandIn, use_stand_in, trouble }
    include models ++> assistant | main { StandIn, Step, use_stand_in }
    include book ++> assistant { LineRow, add_receipt, book_data }
    models ++> reader { answerer }
    models ++> assistant { talker }
    assistant ++> main { answer }
    book ++> assistant {
        ShopRow,
        ReceiptRow,
        LineRow,
        Spent,
        ThingPrices,
        ThingRow,
        shop_rows,
        receipt_rows,
        receipt_lines,
        spending,
        prices_of,
        thing_rows,
    }
    models ++> main { model_problem, photo_refused, trouble }
    reader ++> main { Photo, PhotoError, load_photo, read_receipt }
    book ++> main {
        BOOK_FILE,
        BookError,
        open_book,
        save_book,
        keep_draft,
        receipt_with_digest,
        shop_rows,
        receipt_rows,
        receipt_lines,
        spending,
        prices_of,
        drop_receipt,
    }
}
