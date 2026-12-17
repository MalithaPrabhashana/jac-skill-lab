test "an amount is written with two decimals" {
    assert money_text(1250) == "12.50";
    assert money_text(5) == "0.05";
    assert money_text(-3410) == "-34.10";
    assert money_text(0) == "0.00";
}

test "an amount is read to the cent, the same in the browser and on the server" {
    assert cents_of("12.50") == 1250;
    assert cents_of("12,5") == 1250;
    assert cents_of("1,234") == 123400;
    assert cents_of("007.07") == 707;
    assert cents_of("1.2.3") == -1;
    assert cents_of("1e5") == -1;
    assert cents_of("") == -1;
}
