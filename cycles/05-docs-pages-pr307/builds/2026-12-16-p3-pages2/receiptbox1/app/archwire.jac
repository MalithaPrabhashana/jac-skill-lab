graph layers {
    main | assistant | reader | store;
}

graph spaces {
    space receiptbox: native { entry main; }

    app receiptbox { run receiptbox; }
}

graph import {
    include reader ++> main { reader }
    include store ++> assistant { add_receipt, NewLine }
    store ++> main {
        all_shops,
        all_receipts,
        find_receipt,
        row_of,
        lines_bought,
        spent,
        where,
        delete_receipt,
        load,
        save,
        StoreError,
        NewLine,
        add_receipt,
    }
    store ++> assistant {
        all_shops,
        all_receipts,
        all_things,
        spent,
        where,
        lines_bought,
        ShopRow,
        ReceiptRow,
        ThingRow,
        SpendRow,
        ThingPlaces,
        LineRow,
    }
    assistant ++> main { answer, converse, use_chat_model }
    reader ++> main { check_photo, read_photo, use_model, Photo, PhotoError }
}
