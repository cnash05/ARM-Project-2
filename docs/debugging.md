# Debugging AArch64 with gdb-multiarch

All commands below run **inside your Codespace**. No local ARM computer,
VS Code extension, port forwarding, or separate `gdbserver` is needed.
The Makefile assembles with debug information (`-g`) and keeps symbols.
For your first Lab 2 session, follow [Getting started](../ASSIGNMENT.md#getting-started)
to inspect the arguments and array in a single search test.

## First session: two terminals

1. Open a terminal with **Terminal → New Terminal**. Run `make debug`.
   QEMU prints that it is waiting for a debugger. This is expected.
2. Open a second terminal using the terminal panel's **+** button. Run `make gdb`.
   You will see `(gdb)`. The target is initially paused at `_start`; the command
   has already connected, set a breakpoint at `main`, and enabled instruction display.
3. At the GDB prompt, type `continue`. It stops before `main` executes.
4. Type `list` to see source, then `disassemble main` to see instructions.
5. Use `si` to execute one instruction. Use `ni` to execute one instruction,
   stepping over a procedure call. Repeat the last command by pressing Enter.
6. Type `continue` to run to the next breakpoint or program exit. Type `quit`
   when finished.

Initially the lab procedures branch to `not_implemented` and exit with status 99.
Set breakpoints on your procedure names after implementing them.

Underneath, the targets run these commands (example port 1234):

```sh
qemu-aarch64 -g 1234 build/program
gdb-multiarch -q build/program
```

The corresponding manual GDB connection is `target remote localhost:1234`.
Use `continue` after connecting; `run` is not the startup command for this
remote session. To choose another port, use `make debug PORT=1235` and
`make gdb PORT=1235` in the two terminals.

## Small command reference

| GDB command | Purpose |
| --- | --- |
| `break main` | Stop at the start of `main` |
| `break src/main.s:7` | Stop at a source line containing an instruction. Change the line number as you edit. |
| `info breakpoints` / `delete 2` | List breakpoints / delete breakpoint 2 |
| `continue` or `c` | Resume |
| `si` | Step one instruction, entering a call |
| `ni` | Step one instruction, stepping over a call |
| `info registers x0 x1 x2 x19 x29 x30 sp pc` | Inspect selected registers |
| `p/x $x0` / `p/d $x0` | Display a register in hexadecimal / signed decimal |
| `display/i $pc` | Show the next instruction each time execution stops |
| `x/6dg $x0` | Six signed 64-bit values at the address in `x0` |
| `x/8gx $sp` | Eight 64-bit hexadecimal values on the stack |
| `x/16bx $x0` | Sixteen individual bytes |
| `x/s $x0` | A null-terminated string |
| `disassemble main` | Decode the procedure |
| `bt` | Backtrace, when frame/unwind information permits |
| `finish` | Run until this function returns, when unwinding permits |

In `x/6dg`, `6` is the count, `d` is signed decimal, and `g` selects 8-byte
units. GDB's `w` means **4 bytes**. If you want to inspect an array after a
call, first save its address with `set $array_base = $x0`, then examine
`x/6dg $array_base`; `x0` may hold a result or scratch value after the call.
Likewise, `x/s $x0` only makes sense while `x0` contains a valid string address.

## Follow a nested call

Once you have implemented `insert`, run `make build/tests/insert-middle` to
rebuild the test. Debug it using the two terminals described below and follow
the call to `find_position`.

1. Enter `break *insert` and `continue`. The asterisk stops at the first
   instruction, before your stack setup.
2. Save the incoming return address with `set $caller_return = $x30`.
   Step through the stack setup with `si` and examine the location where
   you saved `x30`. If you used the guide's frame example, that slot is
   at `$sp + 8`.
3. Enter `break *find_position` and `continue`. Use `info registers x0 x1 x2 x30`
   to inspect the search arguments and the new return address. Use
   `x/i $x30` to see the instruction in `insert` where the helper will return.
4. Step out with `si` through the helper's `ret`, or use a temporary
   breakpoint at that return address with `tbreak *$x30` and `continue`.
   Once back in `insert`, `p/d $x0` shows the index returned by the helper.
5. Before `insert` executes its own `ret`, check
   `p $x30 == $caller_return` to verify that it restored the original
   return address.

If LR was not saved and restored, the final return may jump back inside the
procedure instead of returning to its caller. `ni` can then appear to hang.

## Debug a failing test

`make test` prints each test's name. Its log is in `build/logs/NAME.log`.
To debug one test, use its executable instead of `build/program`:

```sh
# First terminal (substitute a name printed by make test):
qemu-aarch64 -g 1234 build/tests/NAME
# Second terminal:
gdb-multiarch -q build/tests/NAME
```

Then enter `target remote localhost:1234`, `break PROCEDURE`, and `continue`.
The procedure name is a label from your `src/` files. Tests also check
preserved registers and restored SP; correct-looking output alone may not pass.

## Rebuilds and common problems

- **Changed source:** end the old session, stop the old QEMU if it remains
  (Ctrl+C in terminal 1), rebuild, and start both commands again. An existing
  QEMU process still runs the old executable.
- **Connection refused:** start QEMU in terminal 1 first and use the same port
  in both terminals.
- **Address already in use:** stop the previous QEMU or use another port.
- **QEMU DSO warning:** some bundled QEMU/GDB versions print a warning about a
  system-supplied DSO string table when connecting. You can proceed with
  breakpoints, instruction stepping, and register inspection.
- **No source lines:** use `make clean && make`, then load the matching executable.
- **`bt` or `finish` looks wrong:** the lab functions omit unwind annotations.
  GDB may have to infer saved register locations. Use `si` and breakpoints
  to follow calls, and inspect SP, LR, and stack memory directly.
- **Infinite loop:** interrupt from GDB with Ctrl+C; if it does not respond,
  stop QEMU from terminal 1 and restart the session. Automated tests time out.

References: [GDB stepping](https://sourceware.org/gdb/current/onlinedocs/gdb.html/Continuing-and-Stepping.html),
[GDB memory examination](https://sourceware.org/gdb/current/onlinedocs/gdb.html/Memory.html),
[QEMU user-mode debugger option](https://www.qemu.org/docs/master/user/main.html).
