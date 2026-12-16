graph layers {
    main | book | models | reader | assistant;
}

graph spaces {
    space receiptbox: native { entry main; }

    app receiptbox { run receiptbox; }
}

graph import {
    book ++> main { Book, BookError }
    include book ++> main { NewReceipt, NewLine, Category }
    book ++> reader { Category, NewReceipt, NewLine, valid_date }
    models ++> reader { MODEL, ModelError, model_error }
    models ++> main { ModelError, use_model, model_ready, model_error }
    models ++> assistant { MODEL }
    book ++> assistant { Book, ShopRow, ReceiptRow, LineRow, Spending, Bought, Purchase }
    include book ++> assistant { NewReceipt, NewLine, Category }
    assistant ++> main { Desk, chat }
    include assistant ++> main { chat_with }
    include reader ++> main { read_with }
    reader ++> main { check_photo, scan, PhotoError }
}
