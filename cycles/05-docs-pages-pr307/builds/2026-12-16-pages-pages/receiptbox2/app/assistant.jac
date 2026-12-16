"""The spending assistant: a chat with the model, whose actions only read the receipt book.

The desk's methods are the model's tools; none of them changes the book, which the chat opens read-only.
"""

import datetime;
import from stdjac { ByStreams, ByEvent, ByTool, Message }

glob STAND_IN: Callable[[list[ByTool], list[Message]], dyn ByStreams] | None = None;

obj Desk {
    has book: Book;

    def shops -> list[ShopRow];
    def receipts(month: str) -> list[ReceiptRow];
    def receipt_lines(receipt: int) -> list[LineRow];
    def spending(month: str, per: str) -> Spending;
    def where_bought(thing: str) -> list[Bought];
    def purchases(thing: str, category: str, shop: str, month: str) -> list[Purchase];
}

sem Desk.shops = "Every shop the kept receipts are from, with how many receipts and the money "
    "spent there.";
sem Desk.receipts = "The kept receipts, oldest first: number, date, shop, number of lines, total.";
sem Desk.receipts.month = "Only receipts of this month, as YYYY-MM; empty for all of them.";
sem Desk.receipt_lines = "The lines of one receipt: the thing, its category, how many, the price "
    "of one, the line's total.";
sem Desk.receipt_lines.receipt = "The receipt's number.";
sem Desk.spending = "How much was spent, in all or in one month, and split by shop or by category.";
sem Desk.spending.month = "Only this month, as YYYY-MM; empty for all time.";
sem Desk.spending.per = "'shop' or 'category' to split the total that way; empty for the total "
    "alone.";
sem Desk.where_bought = "Every shop a thing was bought at, with the lowest and highest price paid "
    "for one and how many times.";
sem Desk.where_bought.thing = "The thing, or a part of its name, such as 'milk'.";
sem Desk.purchases = "Every line bought that fits all the filters given, with its receipt, date, "
    "shop, thing, category, quantity, price of one and total. Empty filters match everything.";
sem Desk.purchases.thing = "A part of the thing's name, such as 'milk'; empty for any.";
sem Desk.purchases.category = "food, household, drink or other; empty for any.";
sem Desk.purchases.shop = "A part of the shop's name; empty for any.";
sem Desk.purchases.month = "The month, as YYYY-MM; empty for any.";

def chat_with(answerer: Callable[[list[ByTool], list[Message]], dyn ByStreams] | None);
def desk_tools(desk: Desk) -> list[ByTool];
def instructions -> str;
def chatter(desk: Desk, conversation: list[Message]) -> dyn ByStreams;
def chat(message: str, desk: Desk, history: list[Message]) -> Iterator[ByEvent] by chatter(
    desk=desk, conversation=history
);

sem chat = "Answer the user's question about their spending, from their kept shop receipts.";
sem chat.message = "What the user said.";
