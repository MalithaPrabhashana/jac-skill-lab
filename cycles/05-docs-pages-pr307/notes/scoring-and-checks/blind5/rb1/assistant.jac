"""The spending assistant: a chat that answers through tools that only read what is kept, printed as it is written."""

import from datetime { date }
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByStreams, ByTool, CodecError, Message }

@reads
def get_today -> str;

sem get_today = "Today's date, YYYY-MM-DD. Use it for 'this month', 'last month' and the like.";

@reads
def get_shops -> list[ShopRow];

sem get_shops = "Every shop receipts were kept from, with how many receipts and the total spent "
    "there.";

@reads
def get_receipts(month: str = "") -> list[ReceiptRow];

sem get_receipts = "The receipts kept, oldest first: number, date, shop, how many lines, total.";
sem get_receipts.month = "Only receipts of this month, YYYY-MM; empty for every receipt.";

@reads
def get_receipt_lines(receipt: int) -> list[LineRow];

sem get_receipt_lines = "The lines of one receipt: thing, category, quantity and what the line "
    "cost. Empty when there is no such receipt.";
sem get_receipt_lines.receipt = "The receipt's number.";

@reads
def get_spent(month: str = "", group: str = "") -> Spending;

sem get_spent = "What was spent: the total, and when grouped, the share of each shop or each "
    "category (food, household, drink, other).";
sem get_spent.month = "Only this month, YYYY-MM; empty for all time.";
sem get_spent.group = "'shop' or 'category' to break the total down; empty for the total alone.";

@reads
def get_where(thing: str) -> list[WhereBought];

sem get_where = "Every shop a thing was bought at, with the lowest and highest price paid for one, "
    "cheapest shop first. Matches part of a name too.";
sem get_where.thing = "The thing, such as 'milk'.";

@reads
def get_things -> list[ThingRow];

sem get_things = "Every thing ever bought, with its category and how many receipt lines mention it.";

glob TOOLS: list[ByTool] = [
         get_today,
         get_shops,
         get_receipts,
         get_receipt_lines,
         get_spent,
         get_where,
         get_things,
     ],
     history: list[Message] = [],
     talker: dyn ByStreams = llm(tools=TOOLS, conversation=history, max_output_retries=2);

def answer(message: str) -> Iterator[ByEvent] by talker;

sem answer = "You are Receiptbox's assistant. Answer the user's questions about their shop "
    "receipts and spending, getting every figure from the tools, never from memory or guesswork. "
    "Amounts are in the receipts' own currency: write them with two decimals and no currency sign. "
    "You can only read: if asked to add, change or delete anything, say that the user can do it "
    "with the receiptbox commands. Answer briefly, in plain text without markdown.";
sem answer.message = "What the user said.";

def talk(message: str) -> str;
def run_chat(read_line: Callable[[str], str]);
