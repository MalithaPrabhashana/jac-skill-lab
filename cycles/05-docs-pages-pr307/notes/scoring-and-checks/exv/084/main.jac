graph import core {
    libc ++> host.darwin | host.linux | host.wasi { c_stat }
    win ++> host.windows { wide }
    clock ++> host { now }
}
