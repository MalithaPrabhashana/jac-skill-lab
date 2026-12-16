graph layers {
    receipt | store | reader | assistant | main;
}

graph spaces {
    space receiptbox: native { entry main; }

    app receiptbox { run receiptbox; }
}

graph import {
    receipt ++> store | reader { ReadReceipt }
    store ++> main {
        is_month,
        shop_rows,
        receipt_rows,
        spending,
        prices_of,
        NotFound,
        BadBox,
        things_like,
        delete_receipt,
        save_box,
        load_box,
        add_read,
        receipt_row,
        line_rows,
    }
    store ++> assistant {
        shop_rows,
        receipt_rows,
        line_rows,
        thing_rows,
        spending,
        prices_of,
        ShopRow,
        ReceiptRow,
        LineRow,
        ThingRow,
        Spending,
        ThingPrices,
    }
    reader ++> main { check_photo, model_ready, read_photo, ModelFailed, PhotoRefused }
    reader ++> assistant { explain, ModelFailed }
    assistant ++> main { start_chat, reply }
    include store ++> assistant { keep_receipt, clear_box, NotFound }
    include reader ++> main { reader }
}
