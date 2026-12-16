"""The chat about spending: a model that answers through tools that only read what receiptbox keeps."""

import sys;
import from datetime { date }
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByStreams, ByTool, CodecError, Message }

glob STANDIN: Callable[[list[ByTool], list[Message]], dyn ByStreams] | None = None,
     GUIDE: str = "You answer questions about the user's shopping receipts. Use the tools to look "
         "things up; never guess figures. Prices and totals are in the receipts' own currency, "
         "written with two decimals. You can only read: if asked to add, change or delete "
         "anything, say which receiptbox command does it (add, delete). Answer briefly, in plain "
         "text without markdown tables.";

@reads
def today -> str;

@reads
def list_shops -> str;

@reads
def list_receipts(month: str = "") -> str;

@reads
def spending(month: str = "", group: str = "") -> str;

@reads
def where_bought(thing: str) -> str;

sem today = "Today's date, as YYYY-MM-DD: for questions such as 'this month' or 'last May'.";
sem list_shops = "Every shop with how many receipts are kept from it and what was spent there.";
sem list_receipts = "The receipts, oldest first, each with every line: thing, category, quantity, "
    "price for one, line amount.";
sem list_receipts.month = "Only receipts of this month, as YYYY-MM; empty for all.";
sem spending = "What was spent, in all or grouped by shop or by category (food, household, drink, "
    "other).";
sem spending.month = "Only this month, as YYYY-MM; empty for all months.";
sem spending.group = "'shop', 'category', or empty for one total.";
sem where_bought = "Every shop a thing was bought at, with the lowest and highest price paid for "
    "one there.";
sem where_bought.thing = "The thing, such as milk; it matches a whole name or a part of one.";

glob TOOLS: list[ByTool] = [today, list_shops, list_receipts, spending, where_bought];

def chat_model(tools: list[ByTool], conversation: list[Message]) -> dyn ByStreams;

def answer(message: str, history: list[Message]) -> Iterator[ByEvent] by chat_model(
    tools=TOOLS, conversation=history
);

sem answer = "Answer the user's question about their spending, using the tools.";
sem answer.message = "What the user said.";

def say(message: str, history: list[Message], live: bool) -> str;

def chat -> int;
