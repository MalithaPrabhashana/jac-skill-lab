"""Tests for the banking system."""

import from core.money { Money }
import from core.errors { InsufficientFundsError, UnknownAccountError, FrozenAccountError }
import from accounts.account { Account }
import from storage.registry { add_account, get_account }
import from services.transfers { deposit, withdraw, transfer }

test "deposit increases balance" {
    add_account(Account(id="t1", owner="Test1"));
    deposit("t1", Money(cents=1000));
    assert get_account("t1").balance.cents == 1000;
}

test "withdraw decreases balance" {
    add_account(Account(id="t2", owner="Test2"));
    deposit("t2", Money(cents=1000));
    withdraw("t2", Money(cents=400));
    assert get_account("t2").balance.cents == 600;
}

test "transfer moves money between accounts" {
    add_account(Account(id="t3", owner="Test3"));
    add_account(Account(id="t4", owner="Test4"));
    deposit("t3", Money(cents=1000));
    transfer("t3", "t4", Money(cents=300));
    assert get_account("t3").balance.cents == 700;
    assert get_account("t4").balance.cents == 300;
}

test "withdraw too much raises insufficient funds" {
    add_account(Account(id="t5", owner="Test5"));
    deposit("t5", Money(cents=100));
    raised = False;
    try {
        withdraw("t5", Money(cents=200));
    } except InsufficientFundsError {
        raised = True;
    }
    assert raised;
}

test "unknown account raises" {
    raised = False;
    try {
        get_account("does-not-exist");
    } except UnknownAccountError {
        raised = True;
    }
    assert raised;
}

test "frozen account raises" {
    account = Account(id="t6", owner="Test6", frozen=True);
    add_account(account);
    raised = False;
    try {
        deposit("t6", Money(cents=100));
    } except FrozenAccountError {
        raised = True;
    }
    assert raised;
}
