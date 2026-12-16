"""The assistant: a chat about spending, answered through tools that only read the receipts kept."""

import time;
import from jaclang.comptime { reads }
import from stdjac { ByEvent, ByStreams, ByTool, Message }

@reads
def list_shops -> list[ShopRow];

sem list_shops = "Every shop a kept receipt is from, with how many receipts, what was spent there "
    "in all, and the last date.";

@reads
def list_receipts(month: str = "", shop: str = "") -> list[ReceiptRow];

sem list_receipts = "The kept receipts, oldest first, each with its number, shop, date, total and "
    "every line (thing, qty, price of one, line total, category).";
sem list_receipts.month = "Only receipts of this month, as YYYY-MM; empty for every month.";
sem list_receipts.shop = "Only receipts from shops whose name holds this, without case; empty for "
    "every shop.";

@reads
def spending(month: str = "", by_what: str = "") -> list[Spend];

sem spending = "What was spent, added up from the kept receipts: in all (one row keyed 'total'), "
    "or split by shop or by category.";
sem spending.month = "Only receipts of this month, as YYYY-MM; empty for every month.";
sem spending.by_what = "'' for the total, 'shop' to split by shop, 'category' to split by category "
    "(food, household, drink, other).";

@reads
def prices(thing: str) -> list[Price];

sem prices = "Every shop a thing was bought at, with the lowest and highest price paid for one, "
    "how many times and the last date. Matched without case; if no thing has the name, every thing "
    "whose name holds it.";
sem prices.thing = "The thing, such as milk or coffee beans.";

@reads
def list_things(category: str = "") -> list[Line];

sem list_things = "Every thing bought, with its category, the quantity bought in all, the average "
    "price of one and the total spent on it.";
sem list_things.category = "Only things of this category (food, household, drink or other); empty "
    "for all.";

glob TOOLS: list[ByTool] = [list_shops, list_receipts, spending, prices, list_things];

glob history: list[Message] = [];

glob talker: dyn ByStreams = llm(
    tools=TOOLS, conversation=history, system_prompt=instructions(), max_tokens=2000
);

def instructions -> str;

def answer(question: str) -> Iterator[ByEvent] by talker;

sem answer = "Answer the user's question about their shop spending.";
sem answer.question = "What the user asked.";
