"""The spending assistant: a chat whose tools only read the receipts kept, printed as the model writes it."""

import from jaclang.comptime { reads }
import from stdjac { ByEvent, ByEventKind, Message }

glob chat_model: str = "";

@reads
def list_shops -> list[ShopRow];

sem list_shops = "Every shop receipts were kept from, with how many receipts and how much was "
    "spent there in all.";

@reads
def list_receipts(month: str = "") -> list[ReceiptRow];

sem list_receipts = "The receipts kept, oldest first: number, date, shop, how many lines, total.";
sem list_receipts.month = "Only receipts of this month, written YYYY-MM; empty for all.";

@reads
def list_things -> list[ThingRow];

sem list_things = "Every thing ever bought, by the name the receipts give it, with its category "
    "and how many times it was bought.";

@reads
def spending(month: str = "", split: str = "") -> list[SpendRow];

sem spending = "How much was spent. Without split, one row labelled 'total'; split by 'shop' or "
    "'category', one row each.";
sem spending.month = "Only this month, written YYYY-MM; empty for every month.";
sem spending.split = "'shop', 'category', or empty for the total.";

@reads
def prices(thing: str) -> list[ThingPlaces];

sem prices = "For each thing whose name holds these words, every shop it was bought at, with the "
    "lowest and highest price paid for one and how many times.";
sem prices.thing = "The thing, or part of its name, such as 'milk'.";

@reads
def purchases(
    month: str = "", shop: str = "", category: str = "", thing: str = "", receipt: int = 0
) -> list[LineRow];

sem purchases = "The lines bought, each with its receipt, date, shop, thing, category, quantity, "
    "price of one and total. Every filter left empty matches everything.";
sem purchases.month = "Only this month, written YYYY-MM.";
sem purchases.shop = "Only at this shop, by its full name as list_shops gives it.";
sem purchases.category = "Only this category: food, household, drink or other.";
sem purchases.thing = "Only things whose name holds these words.";
sem purchases.receipt = "Only this receipt's number; 0 for any.";

def answer(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    model=chat_model,
    tools=[list_shops, list_receipts, list_things, spending, prices, purchases],
    conversation=history,
);

sem answer = "You are Receiptbox's assistant. Answer the user's questions about their shopping and "
    "spending from the receipts they kept.\n"
    "Look every figure up with the tools and never guess one; when the tools find nothing, say "
    "so.\n"
    "The tools only read: you cannot add, change or delete anything. If asked to, say that the "
    "receiptbox commands `add` and `delete` do that.\n"
    "Months are written YYYY-MM; use today's date for words such as 'this month' or 'last May'. "
    "Categories are food, household, drink and other.\n"
    "Amounts are in the receipts' currency, with two decimals. Answer briefly, in plain sentences "
    "or a short list, without markdown tables or headings.";
sem answer.message = "What the user just said.";
sem answer.today = "Today's date, YYYY-MM-DD.";

def use_chat_model(name: str);
def category_of(text: str) -> str;
def converse(
    questions: Iterator[str],
    ask: Callable[[str, list[Message]], Iterator[ByEvent]],
    write: Callable[[str], None],
) -> list[Message];
