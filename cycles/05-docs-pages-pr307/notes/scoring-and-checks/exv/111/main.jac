# expect: E1094, E1001
node Dir {}

walker Wide {
    can at_dir with Dir entry {
        visit "next";
        visit :"front": [-->];
    }
}

with entry {
    Dir() spawn Wide();
}
