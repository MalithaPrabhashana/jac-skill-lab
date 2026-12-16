"""The assistant: a chat about spending, answered by the model through tools that only read the receipts."""

import datetime;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByStreams, ByTool, CodecError, Message }

@reads
def list_shops -> list[ShopRow];

sem list_shops = "Every shop, with how many receipts are from it and what was spent there in all.";

@reads
def list_receipts(month: str = "") -> list[ReceiptRow];

sem list_receipts = "The receipts, oldest first: number, date, shop, how many lines, total.";
sem list_receipts.month = "Only this month's receipts, written YYYY-MM; empty for all of them.";

@reads
def receipt_lines(receipt: int) -> ReceiptDetail | None;

sem receipt_lines = "One receipt with every line on it: thing, category, quantity, unit price, "
    "amount. None if there is no such receipt.";
sem receipt_lines.receipt = "The receipt's number.";

@reads
def spent(month: str = "", split_by: str = "") -> Spending;

sem spent = "What was spent, in all or in one month, as a total or split by shop or by category "
    "(food, household, drink, other).";
sem spent.month = "Only this month, written YYYY-MM; empty for all time.";
sem spent.split_by = "'shop' or 'category' to split the total; empty for the total alone.";

@reads
def prices(thing: str) -> list[ThingPrices];

sem prices = "Every shop a thing was bought at, with the lowest and highest price paid for one "
    "there. A part of a name finds every thing whose name holds it.";
sem prices.thing = "The thing, or a part of its name: 'milk' finds 'Milk 1L'.";

@reads
def list_things -> list[ThingRow];

sem list_things = "Every thing ever bought, with its category and how many receipt lines it is on. "
    "Use it to find the names the receipts use.";

glob TOOLS: list[ByTool] = [list_shops, list_receipts, receipt_lines, spent, prices, list_things];

glob stand_in: Callable[[list[Message]], dyn ByStreams] | None = None;

def answerer(conversation: list[Message]) -> dyn ByStreams;

def answer(question: str, today: str, history: list[Message]) -> Iterator[ByEvent] by answerer(
    conversation=history
);

sem answer = "You are Receiptbox's assistant. Answer the user's question about their spending from "
    "their kept shop receipts. Look every figure up with the tools and never guess one; if the "
    "receipts do not say, say so. Amounts are in the receipts' currency, with two decimals. Months "
    "are written YYYY-MM: work out 'May' or 'last month' from today's date. Answer briefly, in "
    "plain text with no markdown. You can only read the receipts: you cannot add, change or delete "
    "anything, and say so when asked to.";
sem answer.question = "What the user asked.";
sem answer.today = "Today's date, YYYY-MM-DD.";

def turn(question: str, history: list[Message], emit: Callable[[str], None]);

def chat(lines: Iterator[str], emit: Callable[[str], None]) -> int;
