"""The spending assistant: its tools, which only read the receipt box, and the chat that answers through them."""

import datetime;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByStreams, ByTool, CodecError, Message }

@reads
def today -> str;

sem today = "Today's date, YYYY-MM-DD: the year a month named without one is in.";

@reads
def list_shops -> list[ShopRow];

sem list_shops = "Every shop receipts are kept from, with how many receipts and everything spent "
    "there.";

@reads
def list_receipts(month: str) -> list[ReceiptRow];

sem list_receipts = "The receipts kept, oldest first, each with its number, date, shop and total.";
sem list_receipts.month = "Only receipts of this month, YYYY-MM; empty for every receipt.";

@reads
def list_lines(receipt: int) -> list[LineRow];

sem list_lines = "The lines of one receipt: each thing bought, its category, how many, the price "
    "of one and the line's amount.";
sem list_lines.receipt = "The receipt's number, as list_receipts gives it.";

@reads
def list_things -> list[ThingRow];

sem list_things = "Every thing ever bought, with its category and how many receipts have it. Use "
    "it to find a thing's exact name before asking where_bought.";

@reads
def total_spent(month: str, split: str) -> Spending;

sem total_spent = "What was spent in all, or in one month, optionally split by shop or by category.";
sem total_spent.month = "The month, YYYY-MM; empty for all time.";
sem total_spent.split = "'shop' or 'category' to split the total; empty for the total alone. The "
    "categories are food, household, drink and other.";

@reads
def where_bought(thing: str) -> ThingPrices;

sem where_bought = "Every shop a thing was bought at, cheapest first, with the lowest and highest "
    "price paid for one.";
sem where_bought.thing = "The thing's name as list_things gives it.";

glob TOOLS: list[ByTool] = [
    today,
    list_shops,
    list_receipts,
    list_lines,
    list_things,
    total_spent,
    where_bought,
];

glob history: list[Message] = [];

glob talker: dyn ByStreams = llm(tools=TOOLS, conversation=history, max_react_iterations=10);

def assistant(message: str) -> Iterator[ByEvent] by talker;

sem assistant = "You answer questions about the user's shopping and spending, from the shop "
    "receipts they keep. Look everything up with the tools, and never guess an amount, a date or a "
    "price. A month the user names without a year is in the year today gives, unless that month is "
    "still to come. Amounts are in the receipts' own currency: write them with two decimals and no "
    "currency sign. You can only read the receipts: when asked to add, change or delete one, say "
    "that the receiptbox commands do that. Answer briefly, in plain text without markdown.";
sem assistant.message = "What the user said.";

def start_chat;

def reply(message: str) -> Iterator[str];
