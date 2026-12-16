graph layers {
    main | assistant | reading | spending | trouble | ledger;
}

graph spaces {
    space receiptbox: native { entry main; }

    app receiptbox { run receiptbox; }
}

graph import {
    ledger ++> spending {
        Receipt,
        Thing,
        Category,
        NotFound,
        all_shops,
        receipts_at,
        total_of,
        all_receipts,
        lines_of,
        shop_of,
        thing_of,
        key_of,
        thing_named,
        all_things,
        lines_of_thing,
        receipt_of,
        find_receipt,
    }
    ledger ++> main {
        NotFound,
        BadData,
        load,
        save,
        delete_receipt,
        same_receipt,
        add_receipt,
        lines_of,
        shop_of,
        total_of,
    }
    ledger ++> reading { ReceiptIn }
    trouble ++> [
        reading | assistant { ModelTrouble, explain },
        main { ModelTrouble },
    ]
    reading ++> main { BadPhoto, open_photo, read_receipt }
    include ledger ++> spending { add_receipt, ReceiptIn, LineIn }
    include ledger ++> reading { Category }
    include ledger ++> main { all_receipts, all_shops, all_things }
    include reading ++> main { use_reader }
    include ledger ++> assistant {
        add_receipt,
        ReceiptIn,
        LineIn,
        Category,
        all_receipts,
        total_of,
        Thing,
    }
    spending ++> main { money, check_month, shops_text, receipts_text, spent_text, where_text }
    spending ++> assistant {
        shops_text,
        receipts_text,
        receipt_text,
        spent_text,
        where_text,
        things_text,
    }
    assistant ++> main { chat }
}
