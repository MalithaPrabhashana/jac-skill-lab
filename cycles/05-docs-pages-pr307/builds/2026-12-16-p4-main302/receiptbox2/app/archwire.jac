graph layers {
    main | assistant | reader | store | model;
}

graph spaces {
    space receiptbox: native { entry main; }

    app receiptbox { run receiptbox; }
}

graph import {
    model ++> store {
        ReadReceipt,
        ShopRow,
        ReceiptRow,
        LineRow,
        Total,
        PriceAt,
        ThingPrices,
        NotFound,
    }
    model ++> main {
        ReadReceipt,
        ShopRow,
        ReceiptRow,
        Total,
        ThingPrices,
        NotFound,
        BadPhoto,
        ModelUnusable,
    }
    model ++> reader { ReadReceipt, BadPhoto, ModelUnusable }
    include model ++> reader { Category }
    store ++> main { Store, open_store, money, cents }
    reader ++> main { Photo, check_photo, key_problem, read_photo }
    reader ++> assistant { model_problem }
    store ++> assistant { Store }
    model ++> assistant { ModelUnusable }
    assistant ++> main { chat_loop }
    include reader ++> main { use_answerer }
    include model ++> main { PriceAt }
    include store ++> assistant { open_store }
    include model ++> assistant { ReadReceipt, ReadLine, Category, NotFound }
    include model ++> store { ReadLine, Category }
}
