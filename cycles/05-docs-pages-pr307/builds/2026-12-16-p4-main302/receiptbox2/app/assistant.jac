"""The spending assistant: read-only tools, the chat it streams, and the loop that talks with the user."""

import sys;
import datetime;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, CodecError, Message }

glob kept: Store | None = None;

obj ShopInfo {
    has name: str,
        receipts: int,
        spent: float;
}

obj ReceiptInfo {
    has receipt: int,
        shop: str,
        date: str,
        lines: int,
        total: float;
}

obj Bought {
    has receipt: int,
        date: str,
        shop: str,
        thing: str,
        category: str,
        qty: float,
        unit_price: float,
        total: float;
}

obj Spend {
    has key: str,
        amount: float;
}

obj PriceSeen {
    has shop: str,
        lowest: float,
        highest: float,
        times_bought: int;
}

obj Prices {
    has thing: str,
        shops: list[PriceSeen];
}

def store_now -> Store;

@reads
def list_shops -> list[ShopInfo];

@reads
def list_receipts -> list[ReceiptInfo];

@reads
def spending(month: str = "", split: str = "") -> list[Spend];

@reads
def purchases(
    month: str = "", shop: str = "", category: str = "", thing: str = "", receipt: int = 0
) -> list[Bought];

@reads
def prices(thing: str) -> list[Prices];

glob TOOLS: list[ByTool] = [list_shops, list_receipts, spending, purchases, prices];

def context_now(today: str) -> str;

def chat(message: str, history: list[Message], context: str) -> Iterator[ByEvent] by llm(
    tools=TOOLS, conversation=history, system_prompt=context
);

def tool_note(event: ByEvent) -> str;

def answer_turn(events: Iterator[ByEvent]) -> str;

def chat_loop(store: Store) -> int;

sem list_shops = "Every shop a kept receipt is from, with how many receipts and the total spent "
    "there.";
sem list_receipts = "Every kept receipt: its number, shop, date (YYYY-MM-DD), number of lines and "
    "total.";
sem spending = "The total spent, in all or in one month, optionally split by shop or by category.";
sem spending.month = "A month as YYYY-MM, such as 2026-05; empty for all months.";
sem spending.split = "'shop' or 'category' to split the total; empty for one total.";
sem purchases = "The things bought, one line each, picked by any of month, shop, category, thing "
    "and receipt. Use it to answer what was bought, when, where, how many and at what price.";
sem purchases.month = "A month as YYYY-MM; empty for any month.";
sem purchases.shop = "Part of a shop's name, any case; empty for any shop.";
sem purchases.category = "One of food, household, drink, other; empty for any category.";
sem purchases.thing = "Part of the thing's name, any case, such as milk; empty for any thing.";
sem purchases.receipt = "A receipt's number; 0 for any receipt.";
sem prices = "For a thing, every shop it was bought at, with the lowest and highest price paid for "
    "one, cheapest shop first. Use it for where something is cheapest.";
sem prices.thing = "The thing, or part of its name, any case, such as milk.";
sem chat = "Answer the user's questions about their shopping and spending, from the receipts they "
    "keep, in a sentence or a short list. Use the tools for every fact and number: never guess. A "
    "month the user names without a year is the most recent such month the receipts have. Amounts "
    "have no currency sign: write them with two decimals. Things are in four categories: food, "
    "household, drink, other. You can only read, never change anything: if asked to add, change or "
    "delete something, say so, and that the user can run `receiptbox add PHOTO` or `receiptbox "
    "delete RECEIPT` themselves.";
sem chat.message = "What the user said.";
