# storage-linked-list

Storage-backed ordered linked list for EVM addresses. `insert` keeps addresses sorted in ascending order; `next` returns the successor. This is a learning-sized Solidity example with no imports or external tooling.

## Quick start

```bash
SOLC_BIN=solc ./scripts/compile.sh
```

Sample output:

```text
solc, the solidity compiler commandline interface
Version: 0.8.20+commit...
wrote artifacts to .../build
```

## Compile script options

| Variable | Default | Purpose |
| --- | --- | --- |
| `SOLC_BIN` | `solc` | Path to a solc >= 0.8.20 binary |
| `OUT_DIR` | `./build` | Directory for `.bin` and `.abi` artifacts |

The script has no flags. Set environment variables before invoking it.

## Contract calls

| Call | Kind | Notes |
| --- | --- | --- |
| `insert(address)` | write | Reverts on zero address or duplicate |
| `insertMany(address[])` | write | Limited by `maxBatchSize` |
| `next(address)` | view | Reverts if address is not a member |
| `head()` / `tail()` | view | Return `address(0)` when empty |
| `all()` | view | Returns the full list; use for small lists only |

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Artifacts written successfully |
| non-zero | `solc` missing, wrong version, or compile failure |

## Checks

```bash
solc --bin --abi StorageLinkedList.sol
```

See `docs/gas-notes.md` for storage layout notes and `deployment-checklist.md` before deploying.
