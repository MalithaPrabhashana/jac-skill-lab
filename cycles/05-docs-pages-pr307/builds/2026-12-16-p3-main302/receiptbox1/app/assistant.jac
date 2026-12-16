"""The spending assistant: a chat whose answers are streamed, and whose tools only read the kept receipts."""

import datetime;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, CodecError, Message }

@reads
def list_shops -> list[ShopTotal];

sem list_shops = "Every shop a kept receipt is from, with how many receipts and what was spent "
    "there in all.";

@reads
def list_receipts(month: str) -> list[ReceiptSummary];

sem list_receipts = "The kept receipts, oldest first: number, date, shop, how many things and "
    "total.";
sem list_receipts.month = "Only this month, as YYYY-MM; an empty string for every receipt.";

@reads
def show_receipt(number: int) -> ReceiptDetail | None;

sem show_receipt = "One receipt with each thing bought on it: count, price of one, amount and "
    "category. None when no receipt has that number.";
sem show_receipt.number = "The receipt's number.";

@reads
def spent_on(month: str, group: str) -> Spending;

sem spent_on = "What was spent: the total and the number of receipts, and with a group, the total "
    "split into parts by shop or by category (food, household, drink, other).";
sem spent_on.month = "Only this month, as YYYY-MM; an empty string for all time.";
sem spent_on.group = "'shop' or 'category' to split the total; an empty string for the total alone.";

@reads
def prices_of(thing: str) -> list[ThingPrices];

sem prices_of = "Every shop a thing was bought at, with the lowest and highest price paid for one "
    "and how many times it was bought there, cheapest shop first. A name matches a thing exactly, "
    "else every thing whose name contains it. Empty when nothing matches.";
sem prices_of.thing = "The thing, such as milk.";

@reads
def list_things -> list[str];

sem list_things = "The name of every thing ever bought on a kept receipt.";

glob TOOLS: list[ByTool] = [
    list_shops,
    list_receipts,
    show_receipt,
    spent_on,
    prices_of,
    list_things,
];

def assistant(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=TOOLS, conversation=history, max_tokens=2000
);

sem assistant = "You are Receiptbox's assistant. Answer the user's questions about their spending, "
    "from the receipts they keep, which only the tools can tell you about: always look with them "
    "rather than guess, and never make up numbers. You can only read; if asked to change anything, "
    "say that you cannot, and that the receiptbox commands do it. A month named without a year is "
    "the most recent such month up to today. Amounts are in the receipts' own currency, written "
    "with two decimals. Answer briefly, in plain text without markdown.";
sem assistant.message = "What the user said.";
sem assistant.today = "Today's date, YYYY-MM-DD.";

glob ASK: Callable[[str, str, list[Message]], Iterator[ByEvent]] = assistant;

def answer(message: str, history: list[Message]) -> str;

def chat;
