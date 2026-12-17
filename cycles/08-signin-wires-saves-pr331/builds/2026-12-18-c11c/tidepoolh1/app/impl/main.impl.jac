impl typed_letters -> str {
    letters = "";
    code = GetCharPressed();
    while code != 0 {
        letters += chr(code);
        code = GetCharPressed();
    }
    return letters;
}
