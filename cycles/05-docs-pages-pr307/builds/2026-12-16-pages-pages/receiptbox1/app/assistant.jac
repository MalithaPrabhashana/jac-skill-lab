"""The assistant: a chat about spending, answered through tools that only read, each answer printed as it is written."""

import sys;
import from datetime { date }
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByStreams, ByTool, CodecError, Message }

glob standin: Callable[[list[Message]], dyn ByStreams] | None = None;

@reads
def list_shops -> str;

@reads
def list_receipts(month: str = "") -> str;

@reads
def show_receipt(receipt: int) -> str;

@reads
def spending(month: str = "", split: str = "") -> str;

@reads
def where_bought(thing: str) -> str;

@reads
def list_things(category: str = "") -> str;

sem list_shops = "Every shop with a kept receipt: how many receipts and how much was spent there.";
sem list_receipts = "The kept receipts, oldest first: number, date, shop, how many lines, total.";
sem list_receipts.month = "Only this month, as YYYY-MM; empty for every receipt.";
sem show_receipt = "One receipt's lines: each thing, its category, how many, the price of one and "
    "of the line.";
sem show_receipt.receipt = "The receipt's number, as list_receipts gives it.";
sem spending = "How much was spent, in all or in one month, and split by shop or by category when "
    "asked.";
sem spending.month = "Only this month, as YYYY-MM; empty for all time.";
sem spending.split = "'shop', 'category', or empty for the total alone.";
sem where_bought = "Every shop a thing was bought at, how often, and the lowest and highest price "
    "paid for one.";
sem where_bought.thing = "The thing, or a word of its name such as milk.";
sem list_things = "Every thing bought, with its category, how many times it was bought and what "
    "was spent on it.";
sem list_things.category = "Only this category: food, household, drink or other; empty for every "
    "thing.";

glob TOOLS: list[ByTool] = [
    list_shops,
    list_receipts,
    show_receipt,
    spending,
    where_bought,
    list_things,
];

def use_chatter(make: Callable[[list[Message]], dyn ByStreams] | None);
def chatter(history: list[Message]) -> dyn ByStreams;
def answer(question: str, today: str, history: list[Message]) -> Iterator[ByEvent] by chatter(
    history
);
def say(question: str, history: list[Message]) -> str;
def chat -> int;

sem answer = "Answer the user's question about what they spent, from the receipts they keep, which "
    "the tools read. Look the figures up with the tools; never guess them. A month the user names "
    "without a year is the latest such month that is not after today. Give amounts with two "
    "decimal places, without a currency sign, since the receipts give none. When the receipts do "
    "not answer the question, say so. You cannot add, change or delete receipts: when asked, say "
    "that `receiptbox add PHOTO` and `receiptbox delete RECEIPT` do. Answer in a few short "
    "sentences of plain text, without markdown.";
sem answer.question = "What the user asked.";
sem answer.today = "Today's date, as YYYY-MM-DD.";
