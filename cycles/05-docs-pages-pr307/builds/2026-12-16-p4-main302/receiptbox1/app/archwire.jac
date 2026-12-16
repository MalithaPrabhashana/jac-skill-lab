graph layers {
    book | reader | assistant | main;
}

graph spaces {
    space receiptbox: native { entry main; }

    app receiptbox { run receiptbox; }
}

graph import {
    book ++> main {
        BadFile,
        NotFound,
        add_receipt,
        cents_of,
        delete_receipt,
        find_receipt,
        load,
        money,
        month_ok,
        price_rows,
        receipt_rows,
        receipt_with,
        save,
        shop_of,
        shop_rows,
        spent_rows,
        total_of,
    }
    book ++> reader { Bought, Category, cents_of }
    book ++> assistant {
        NotFound,
        line_rows,
        money,
        month_ok,
        price_rows,
        receipt_rows,
        shop_rows,
        spent_rows,
        thing_rows,
    }
    reader ++> assistant { why }
    assistant ++> main { chat }
    include book ++> assistant { Bought, Category, add_receipt }
    include reader ++> main { use_reader }
    reader ++> main {
        BadPhoto,
        ModelUnusable,
        Photo,
        bought_of,
        clean_date,
        photo_of,
        read_receipt,
    }
}
