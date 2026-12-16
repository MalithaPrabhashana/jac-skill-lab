graph layers {
    store | reader | assistant | main;
}

graph spaces {
    space receiptbox: native { entry main; store | reader; }

    app receiptbox { run receiptbox; }
}

graph import {
    store ++> main {
        shops,
        receipts,
        spent,
        where,
        delete_receipt,
        load,
        save,
        money,
        NotFound,
        BadData,
        add_receipt,
    }
    store ++> reader { ReadReceipt }
    include store ++> reader { Category }
    include reader ++> main { READER }
    include store ++> assistant { add_receipt, ReadReceipt, Bought, Category }
    store ++> assistant { shops, receipts, spent, where, money, NotFound }
    reader ++> assistant { why, ModelProblem }
    assistant ++> main { chat }
    reader ++> main { photo_file, read_photo, PhotoProblem, ModelProblem }
}
