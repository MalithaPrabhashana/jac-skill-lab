graph layers {
    main | store | reader | models | assistant;
}

graph spaces {
    space receiptbox: native { entry main; }

    app receiptbox { run receiptbox; }
}

graph import {
    store ++> main { Book, Line, ReceiptRow, valid_month, valid_date }
    reader ++> main { Photo, PhotoError, Reading, check_photo, read_photo }
    models ++> main { key_missing, trouble }
    assistant ++> main { answer }
    include reader ++> main { reader }
    include assistant ++> main { talker, history, TOOLS }
    store ++> assistant { Book, Line, ReceiptRow, ShopRow, Spend, Price }
}
