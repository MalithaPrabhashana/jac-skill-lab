graph layers {
    model | store | reader | assistant | main;
}

graph spaces {
    space receiptbox: native { entry main; }

    app receiptbox { run receiptbox; }
}

graph import {
    model ++> store { Reading, ReadLine, Category }
    model ++> reader { Reading }
    include model ++> reader { Category }
    include model ++> assistant { Reading, ReadLine, Category }
    include store ++> assistant { add_receipt, save_box }
    include reader ++> main { receipt_reader }
    reader ++> main { take_photo, read_photo, PhotoRefused, ModelUnusable }
    reader ++> assistant { check_key, model_trouble, ModelUnusable }
    assistant ++> main { run_chat }
    store ++> assistant {
        ShopRow,
        ReceiptRow,
        LineRow,
        Spending,
        WhereBought,
        ThingRow,
        shops_list,
        receipts_list,
        receipt_lines,
        spending,
        where_bought,
        things_list,
    }
    store ++> main {
        DATA_FILE,
        load_box,
        save_box,
        shops_list,
        receipts_list,
        spending,
        where_bought,
        delete_receipt,
        add_receipt,
        receipt_total,
    }
}
