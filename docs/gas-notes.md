# Storage and gas notes

## Layout

| Slot | Value |
| --- | --- |
| owner | address |
| paused | bool |
| maxBatchSize | uint256 |
| _length | uint256 |
| _head | address |
| _tail | address |
| _next[address] | address |
| _member[address] | bool |

The compiler packs small values where possible. `owner` and `paused` can share a slot when the surrounding declarations allow it. Mapping entries are stored at `keccak256(key . slot)`.

## Insert cost

- Finding the insertion point walks from `_head` until the next address is larger.
- The walk is O(n) in the number of stored addresses.
- Inserting at the head is O(1).
- Inserting at the tail costs the full walk.

## Batch helper

`insertMany` repeats the same walk for every input. It saves transaction overhead but does not reduce list traversal. Keep batches small and use `maxBatchSize` as a guardrail.

## View helpers

`all()` copies the entire list into memory. Use it for small lists or off-chain calls. Large lists can exceed the RPC gas cap even though the function is marked `view`.

## Practical limits

- Address order is numeric, not insertion order.
- Duplicate addresses revert instead of being ignored.
- The zero address is the sentinel and cannot be inserted.
- Pausing blocks writes but does not affect reads.
