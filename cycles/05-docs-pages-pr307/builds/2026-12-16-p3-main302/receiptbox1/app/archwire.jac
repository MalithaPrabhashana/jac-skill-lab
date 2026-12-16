graph layers {
    scan | ai | book | reader | assistant | main;
}

graph spaces {
    space receiptbox: native { entry main; }

    app receiptbox { run receiptbox; }
}

graph import {
    scan ++> book { Category, LineRead, ReceiptRead }
    scan ++> reader { LineRead, ReceiptRead }
    ai ++> reader { model_problem }
    ai ++> main { ensure_model, ModelUnusable }
    ai ++> assistant { model_problem }
    assistant ++> main { chat }
    book ++> assistant {
        ShopTotal,
        ReceiptSummary,
        ReceiptDetail,
        Spending,
        ThingPrices,
        shop_totals,
        receipt_summaries,
        receipt_detail,
        spending,
        where_bought,
        thing_names,
    }
    reader ++> main { check_photo, read_photo, PhotoRefused }
    book ++> main {
        Book,
        open_book,
        save_book,
        add_receipt,
        delete_receipt,
        receipt_with_digest,
        summary_of,
        receipt_detail,
        shop_totals,
        receipt_summaries,
        spending,
        where_bought,
        NotFound,
        Unreadable,
    }
    include scan ++> reader | assistant { Category }
    include scan ++> assistant { LineRead, ReceiptRead }
    include ai ++> reader | assistant { ModelUnusable }
    include book ++> assistant { open_book, add_receipt }
    include reader ++> main { READER }
}
