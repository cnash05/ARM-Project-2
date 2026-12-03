# Lab 2: Search, insert, and delete in a sorted array

Implement the six procedures in `src/`. Arrays contain unique signed 64-bit
integers in ascending order. Length/capacity/indices are nonnegative 64-bit
values, with `length <= capacity`; buffers contain `capacity` valid slots.
Use signed comparisons for values. Returned lengths fit signed 64 bits.

## Getting started

### 1. Build the starter in your Codespace

Open **Terminal → New Terminal** in the folder containing the `Makefile`,
then run:

```sh
make
make run
```

The starter builds. Running it prints a TODO message and exits with status
99 because `main` is still a stub. Start with the search helper so you can
test one function before wiring together the whole program.

### 2. Get your first search tests to pass

Open `src/find_position.s`. Its three arguments are the base address in
`x0`, the length in `x1`, and the value to search for in `x2`. The result
goes back in `x0`. Replace the TODO comment and `b not_implemented` with
this temporary version:

```asm
    mov x0, #0
    ret
```

Keep the function label and surrounding lines. The
[assembler directives guide](docs/assembler-directives.md) explains them.
Save the file and run `make test GROUP=find`. Expect **3/9 passed**. Index 0
is correct for an empty array, for a target before the first value, and
for a target equal to the first value.

### 3. Inspect the search inputs in GDB

In **terminal 1**, start one of the failing tests and let QEMU wait for GDB:

```sh
qemu-aarch64 -g 1234 build/tests/find-between
```

Open **terminal 2** with the **+** button in the terminal panel, then run:

```sh
gdb-multiarch -q build/tests/find-between
```

Enter these at the `(gdb)` prompt, one line at a time:

```gdb
target remote localhost:1234
break find_position
continue
p/d $x1
p/d $x2
x/3dg $x0
x/dg $x0 + 16
x/i $pc
si
p/d $x0
```

GDB shows a length of **3**, a target of **4**, and an array containing
`[-5, 0, 9]`. Each element takes eight bytes, so the value at the base
address plus 16 bytes is **9**, at index **2**. That is the first element
greater than or equal to 4. After `si`, your temporary instruction has set
`x0` to **0**, which explains the failure. Type `continue` to let the test
finish, then `quit` to leave GDB. See the [GDB walkthrough](docs/debugging.md)
if you need to restart the session.

### 4. Finish the search

Start at index 0. Check the index against the length **before** loading the
element. If you still have an element, compare it with the target using a
signed comparison. Stop at the first value greater than or equal to the
target. If you reach the end, return the length. For example, searching for
10 in `[-5, 0, 9]` returns **3**. That result is an insertion position
past the last element.

Rerun `make test GROUP=find` until all nine tests pass. A linear scan is
enough to complete the lab.

## Interfaces and behavior

| Procedure | Arguments | Result |
| --- | --- | --- |
| `find_position` | `x0=array`, `x1=length`, `x2=value` | `x0`: first index whose value is >= value, or length |
| `insert` | `x0=array`, `x1=length`, `x2=capacity`, `x3=value` | `x0`: new length, -1 for duplicate, -2 for full |
| `delete` | `x0=array`, `x1=length`, `x2=value` | `x0`: new length, -1 for missing value |
| `shift_right` | `x0=array`, `x1=from`, `x2=to` | Shift source interval `[from,to)` one slot right; no return value |
| `shift_left` | `x0=array`, `x1=from`, `x2=to` | Shift source interval `[from,to)` one slot left; no return value |
| `main` | None | Perform the demo sequence, store `demo_length`, return 0 |

Intervals are **half-open**: `[from,to)` includes from but excludes to.
For `from >= to`, both shift helpers do nothing. A nonempty right shift
copies backward; its destinations are `[from+1,to+1)` and slot `to` must
exist. A nonempty left shift copies forward; `from >= 1`, and destinations
are `[from-1,to-1)`. These helpers do not know the current length/capacity:
their callers supply valid bounds. Outside the destination interval, preserve
the buffer. Vacated source-only slots need not be cleared.

`find_position` never changes the array. It may receive a zero pointer when
length is zero. Linear search is sufficient; binary search is an extension.
The same test suite accepts either implementation.

`insert` must call `find_position`, and on success use `shift_right` to open
the slot. Check duplicates before the full-capacity error, so inserting an
existing value into a full array returns -1. Failure leaves the entire buffer
unchanged. The caller owns the length; `insert` returns its new value.

`delete` must call `find_position`, and on success use `shift_left` to close
the gap. Failure leaves the buffer unchanged. On success only the active
prefix of the new length is specified; trailing unused slots are unspecified.
An empty array with zero capacity may have a zero pointer and must not be read.
Preserve all callee-saved registers and restore SP in every procedure.

## Main integration

Keep the supplied labels. Start with `demo_array = [-4, 0, 9]`,
`demo_length = 3`, and `demo_capacity = 8`. Insert 5, update the length from
the result, delete 0, and update the length again. The final active prefix
must be `[-4, 5, 9]`, with `demo_length = 3`. Call your `insert` and `delete`
procedures from `main`; return 0.

## Build the rest in stages

### Practice the shifts

Write the source and destination indices on paper before writing a loop.
Remember that `[1, 3)` contains indices 1 and 2. Start each example with
`[10, 20, 30, 40]`.

| Operation | Copies in order | Result |
| --- | --- | --- |
| `shift_right(array, 1, 3)` | `2 → 3`, then `1 → 2` | `[10, 20, 20, 30]` |
| `shift_left(array, 1, 3)` | `1 → 0`, then `2 → 1` | `[20, 30, 30, 40]` |

Try reversing each copy order on paper. Which value gets overwritten before
you can read it? Implement the two helpers and check them separately with
`make test GROUP=right` and `make test GROUP=left`.

### Put the helpers together

1. Implement `insert` and run `make test GROUP=insert`. After
   `find_position`, use the returned index to check for a duplicate only if
   the index is smaller than the length. Then check capacity.
2. Implement `delete` and run `make test GROUP=delete`. Check the returned
   index and value before shifting. Run `make test GROUP=sequence` once
   both operations work on their own.
3. Implement `main` and run `make test GROUP=main`. Run the full
   `make test` before submitting. See [grading](docs/grading.md).

Before writing a procedure that calls a helper, list the values it needs
after each call. For example, `insert` still needs the base address, length,
capacity, and target once `find_position` returns its index in `x0`. Save
values you still need in stack slots or callee-saved registers. Save your
incoming `x30` before a nested `bl`, and restore it before returning. Keep
the stack aligned to 16 bytes. The [nested call exercise](docs/debugging.md#follow-a-nested-call)
shows how to watch this in GDB.
