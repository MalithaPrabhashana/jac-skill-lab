"""The receipts kept: shops, things bought and receipts joined in a graph, and the spending they add up to."""

enum Category {
    FOOD,
    HOUSEHOLD,
    DRINK,
    OTHER,
}

sem Category.FOOD = "Something to eat, and milk, cream and other dairy.";
sem Category.HOUSEHOLD = "Cleaning, paper goods, toiletries and other things for the home.";
sem Category.DRINK = "Something to drink, or to make a drink from: juice, soda, water, coffee and "
    "tea (beans, ground or leaves), beer, wine.";
sem Category.OTHER = "Anything else.";

node Shop {
    has name: str;
}

node Item {
    has name: str,
        category: Category = Category.OTHER;
}

node Receipt {
    has num: int,
        date: str,
        photo: str = "",
        digest: str = "";
}

edge AtShop: Receipt --> Shop {}

edge Line: Receipt --> Item {
    has qty: float = 1.0,
        price: int = 0,
        amount: int = 0;
}

obj Bought {
    has thing: str,
        category: Category,
        qty: float,
        price: int,
        amount: int;
}

obj ShopRow {
    has shop: str,
        receipts: int,
        spent: float;
}

obj ReceiptRow {
    has receipt: int,
        date: str,
        shop: str,
        lines: int,
        total: float;
}

obj LineRow {
    has thing: str,
        category: str,
        qty: float,
        price: float,
        amount: float;
}

obj ReceiptDetail {
    has receipt: int,
        date: str,
        shop: str,
        total: float,
        lines: list[LineRow];
}

obj Group {
    has name: str,
        spent: float;
}

obj Spending {
    has month: str,
        receipts: int,
        total: float,
        groups: list[Group];
}

obj ShopPrice {
    has shop: str,
        lowest: float,
        highest: float,
        times: int;
}

obj ThingPrices {
    has thing: str,
        category: str,
        shops: list[ShopPrice];
}

obj ThingRow {
    has thing: str,
        category: str,
        times: int;
}

obj Deleted {
    has receipt: int,
        shop: str,
        shop_gone: bool,
        things_gone: list[str];
}

def money(cents: int) -> float;

def cents_of(amount: float) -> int;

def norm(name: str) -> str;

def category_of(word: str) -> Category;

def shop_named(called: str) -> Shop | None;

def item_named(called: str) -> Item | None;

def receipt_numbered(n: int) -> Receipt | None;

def receipt_with_digest(d: str) -> Receipt | None;

def next_num -> int;

def add_receipt(
    shop: str, date: str, lines: list[Bought], photo: str = "", digest: str = "", num: int = 0
) -> Receipt;

def shop_of(r: Receipt) -> Shop;

def total_cents(r: Receipt) -> int;

def in_month(r: Receipt, month: str) -> bool;

def all_receipts(month: str = "") -> list[Receipt];

def receipt_rows(month: str = "") -> list[ReceiptRow];

def lines_of(r: Receipt) -> list[LineRow];

def receipt_detail(n: int) -> ReceiptDetail | None;

def shop_rows -> list[ShopRow];

def spending(month: str = "", grouped: str = "") -> Spending;

def things_like(called: str) -> list[Item];

def prices_of(it: Item) -> ThingPrices;

def where_bought(called: str) -> list[ThingPrices];

def thing_rows -> list[ThingRow];

def delete_receipt(n: int) -> Deleted | None;
