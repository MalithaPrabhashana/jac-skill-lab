import from core.money { Money }
import from core.errors { InsufficientFundsError, UnknownAccountError, FrozenAccountError }
import from accounts.account { Account }
import from services.transfers { deposit, withdraw, transfer }
import from storage.registry { add_account, get_account, list_accounts }

test "money_add_subtract" {
    a = Money(cents=150);
    b = Money(cents=50);
    assert a.add(b).cents == 200;
    assert a.subtract(b).cents == 100;
    assert a.format() == "$1.50";
}

test "deposit_increases_balance" {
    acc = Account(id="t1", owner="Tess");
    deposit(acc, 500);
    assert acc.balance.cents == 500;
    assert len(acc.transactions) == 1;
}

test "withdraw_decreases_balance" {
    acc = Account(id="t2", owner="Wes");
    deposit(acc, 500);
    withdraw(acc, 200);
    assert acc.balance.cents == 300;
}

test "withdraw_insufficient_funds_raises" {
    acc = Account(id="t3", owner="Ivy");
    raised = False;
    try {
        withdraw(acc, 100);
    } except InsufficientFundsError {
        raised = True;
    }
    assert raised;
}

test "frozen_account_raises" {
    acc = Account(id="t4", owner="Fred", frozen=True);
    raised = False;
    try {
        deposit(acc, 100);
    } except FrozenAccountError {
        raised = True;
    }
    assert raised;
}

test "unknown_account_raises" {
    raised = False;
    try {
        get_account("does-not-exist");
    } except UnknownAccountError {
        raised = True;
    }
    assert raised;
}

test "transfer_moves_money_and_records_both_sides" {
    src = Account(id="t5", owner="Sam");
    dst = Account(id="t6", owner="Dana");
    deposit(src, 1000);
    transfer(src, dst, 300, note="rent");
    assert src.balance.cents == 700;
    assert dst.balance.cents == 300;
    assert len(src.transactions) == 2;
    assert len(dst.transactions) == 1;
}

test "registry_add_get_list" {
    acc = Account(id="reg1", owner="Reggie");
    add_account(acc);
    assert get_account("reg1").owner == "Reggie";
    assert any(a.id == "reg1" for a in list_accounts());
}
