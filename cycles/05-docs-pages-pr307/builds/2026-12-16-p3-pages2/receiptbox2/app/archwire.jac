graph layers {
    main | assistant | commands | reader | disk | book | trouble;
}

graph spaces {
    space receiptbox: native { entry main; }

    app receiptbox { run receiptbox; }
}

graph import {
    assistant ++> main { chat }
    trouble ++> assistant { ModelTrouble, model_trouble }
    book ++> assistant {
        ShopRow,
        ReceiptRow,
        ReceiptDetail,
        Spending,
        ThingPrices,
        ThingRow,
        shop_rows,
        receipt_rows,
        receipt_detail,
        spending,
        where_bought,
        thing_rows,
    }
    trouble ++> main { Refused, ModelTrouble, check_key }
    trouble ++> reader { Refused, ModelTrouble, model_trouble }
    reader ++> main { check_photo }
    reader ++> commands { Photo, read_receipt, to_bought }
    book ++> reader { Category, Bought, cents_of }
    trouble ++> commands | disk { Refused }
    disk ++> main { data_path, load, save }
    commands ++> main {
        add_photo,
        show_shops,
        show_receipts,
        show_receipt,
        show_spent,
        show_where,
        do_delete,
        receipt_num,
    }
    book ++> commands {
        receipt_with_digest,
        add_receipt,
        shop_rows,
        receipt_rows,
        receipt_detail,
        spending,
        where_bought,
        delete_receipt,
    }
    book ++> disk { Bought, Receipt, Item, Line, category_of, add_receipt, shop_of, all_receipts }
    include book ++> commands { Bought, Category }
    include book ++> assistant { add_receipt, Bought, Category }
    include book ++> main { all_receipts, delete_receipt }
    include reader ++> main { reader }
    include book ++> disk { delete_receipt }
}
