"""The assistant: a chat about spending, answered by the model through tools that only read the receipts kept."""

import sys;
import from datetime { date }
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByStreams, ByTool, CodecError, Message }

@reads
def list_shops -> str;

sem list_shops = "Every shop, with how many receipts and how much was spent there.";

@reads
def list_receipts -> str;

sem list_receipts = "Every receipt kept, oldest first: its number, date, shop, how many items and "
    "its total.";

@reads
def list_things -> str;

sem list_things = "Every thing ever bought, with its category and on how many receipt lines it is.";

@reads
def spending(month: str = "", group: str = "") -> str;

sem spending = "How much was spent: in all, or split by shop or by category, on every receipt or "
    "those of one month.";
sem spending.month = "Only receipts of this month, written YYYY-MM; empty for all of them.";
sem spending.group = "'shop' or 'category' to split the sum; empty for one sum.";

@reads
def prices(thing: str) -> str;

sem prices = "Every shop a thing was bought at, with the lowest and highest price paid for one "
    "there.";
sem prices.thing = "The thing, or a part of its name, such as 'milk'.";

@reads
def find_lines(month: str = "", shop: str = "", category: str = "", thing: str = "") -> str;

sem find_lines = "The receipt lines that match: their receipt, date, shop, thing, category, how "
    "many, price each and price paid.";
sem find_lines.month = "Only lines of this month, written YYYY-MM; empty for any.";
sem find_lines.shop = "Only lines from shops whose name holds this text; empty for any.";
sem find_lines.category = "Only lines of this category: food, household, drink or other; empty for "
    "any.";
sem find_lines.thing = "Only lines of things whose name holds this text; empty for any.";

glob TOOLS: list[ByTool] = [list_shops, list_receipts, list_things, spending, prices, find_lines];

glob HISTORY: list[Message] = [];

glob TALKER: dyn ByStreams = llm(tools=TOOLS, conversation=HISTORY);

def answer(question: str, today: str) -> Iterator[ByEvent] by TALKER;

sem answer = "You help the user with their shop receipts and what they spent, in a chat in a "
    "terminal. Look every figure up with the tools; never guess one. A month the user names "
    "without a year is in the year of today's date, or the year before when that month is still to "
    "come. Amounts are in the receipts' own currency: write them with two decimals and no currency "
    "sign. You can only read: you can't add, change or delete a receipt. When asked to, say that "
    "`receiptbox add PHOTO` and `receiptbox delete RECEIPT` do that. Answer in a few short "
    "sentences of plain text, without Markdown.";
sem answer.question = "What the user said.";
sem answer.today = "Today's date, YYYY-MM-DD.";

def use_talker(answerer: dyn ByStreams);

def tool_note(event: ByEvent) -> str;

def chat(lines: Iterator[str], interactive: bool = False) -> int;
