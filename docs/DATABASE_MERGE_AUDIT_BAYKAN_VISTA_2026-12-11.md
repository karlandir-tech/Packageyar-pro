# Database merge audit — Baykan Vista normalization — 2026-12-11

## Decision

The catalog entry `بایکان ویستا` was not retained as a separate manufacturer. The available market/service listing explicitly groups `Vista`, `Sun`, `Moon`, and `Naila Plus` as models of the Baykan brand. The database now stores `VISTA` under `بایکان`, and removes the duplicate pseudo-brand entry.

## Evidence and scope

- A Baykan product listing names Naila Plus, Vista, Sun, and Moon as Baykan package models: https://karaj-package.com/baykan/
- A separate service-provider page lists Baykan and Vista as service categories, but does not establish Vista as an independent manufacturer: https://boilar.com/about/
- Search did not locate an official manufacturer manual or model-specific error table for Baykan Vista. Therefore no new Vista error codes were added.

## Data handling

- Added `مدل ویستا VISTA` to Baykan's model list with an explicit unverified-error note.
- Removed the duplicate `بایکان ویستا` brand row.
- Existing Baykan Sun/Moon and Nila Plus error records remain scoped to their current model families and were not copied to Vista.
- No error entries were added, deleted, or rewritten. Existing technical records remain `needs_review`.
- Synced the canonical brand and error JSON files to Android assets.

## Validation

Run `python tool/validate_database.py` after this merge.
