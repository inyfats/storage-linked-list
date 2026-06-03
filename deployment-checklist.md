# Deployment checklist

- [ ] Confirm the compiler is solc 0.8.20 or newer.
- [ ] Run `./scripts/compile.sh` and keep the generated ABI.
- [ ] Check that `maxBatchSize` matches the expected batch size.
- [ ] Decide whether `insert` should be open or gated by a wrapper contract.
- [ ] Pause the contract before any migration or repair.
- [ ] Verify `head()`, `tail()`, and `length()` after a smoke insert.
- [ ] Test duplicate inserts and zero-address inserts on a local chain.
- [ ] Review `docs/gas-notes.md` for the O(n) insert cost.
- [ ] Transfer ownership to the final operator after deployment.
- [ ] Keep the deployment transaction hash with the release notes.
