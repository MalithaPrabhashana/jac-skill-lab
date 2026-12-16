"""The assistant of receiptbox ask: tools that only read the kept receipts, and the chat that answers through them."""

import datetime;
import re;
import from jaclang.comptime { reads }
import from stdjac { ByEvent, Message }

def month_given(month: str) -> str;

@reads
def today -> str;

sem today = "Today's date, YYYY-MM-DD: for questions about this month, last month or a month named "
    "without its year.";

@reads
def shops -> list[ShopRow];

sem shops = "Every shop a kept receipt is from, with how many receipts and what was spent there in "
    "all.";

@reads
def receipts(month: str = "") -> list[ReceiptRow];

sem receipts = "The kept receipts, oldest first, each with its number, date, shop, number of lines "
    "and total.";
sem receipts.month = "Only this month, as YYYY-MM; empty for every receipt.";

@reads
def receipt(number: int) -> list[LineRow];

sem receipt = "The lines of one receipt: each thing bought, its category, how many, the price of "
    "one and the amount. Empty when there is no such receipt.";
sem receipt.number = "The receipt's number, as receipts gives it.";

@reads
def spent(month: str = "", split: str = "") -> Spent;

sem spent = "What was spent, over every receipt or one month, in all and, when asked, split by "
    "shop or by category (food, household, drink, other).";
sem spent.month = "Only this month, as YYYY-MM; empty for every receipt.";
sem spent.split = "'shop' or 'category' to split the total that way; empty for the total alone.";

@reads
def where_bought(thing: str) -> list[ThingPrices];

sem where_bought = "Every shop a thing was bought at, with the lowest and highest price paid for "
    "one there, cheapest shop first. A part of a name finds every thing that has it.";
sem where_bought.thing = "The thing, or a part of its name, such as milk.";

@reads
def things(category: str = "") -> list[ThingRow];

sem things = "Every thing bought, with its category, how many receipt lines have it and what was "
    "spent on it in all.";
sem things.category = "Only this category: food, household, drink or other; empty for all.";

def answer(message: str, history: list[Message]) -> Iterator[ByEvent] by talker(
    tools=[today, shops, receipts, receipt, spent, where_bought, things], conversation=history
);

sem answer = "You are Receiptbox's assistant. Answer the user's questions about their spending "
    "from the shop receipts they kept, looking every figure up with the tools; never guess one. "
    "Amounts are in the receipts' own currency, with two decimals. You can only read: when asked "
    "to add, change or delete anything, say that receiptbox's own commands do that (receiptbox "
    "add, receiptbox delete). A month named without its year is in the year of the receipts, or of "
    "today. Answer briefly, in plain text, without markdown.";
sem answer.message = "What the user said.";
