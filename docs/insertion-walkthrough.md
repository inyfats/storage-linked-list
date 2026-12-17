# Insertion walkthrough

`insert(account)` keeps the list sorted by numeric address value.

1. Reject zero address.
2. Reject an address already in `_member`.
3. If the list is empty, set `_head` and `_tail`.
4. If `account` is smaller than `_head`, link it before the current head.
5. Otherwise walk from `_head` until the next address is larger.
6. Link `account` after `previous` and before `current`.
7. Update `_tail` when `current` is zero.

Example order after inserting `0x30`, `0x10`, `0x20`:

```text
0x10 -> 0x20 -> 0x30 -> 0
```

The zero address is always the end sentinel.
