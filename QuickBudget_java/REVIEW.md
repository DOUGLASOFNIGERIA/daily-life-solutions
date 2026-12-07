# QuickBudget — Review & Next Steps

## What was refined
- Category + note + amount quick entry, monthly total, budget progress/limit warnings.
- Local persistence (SharedPreferences + JSON), long-press delete.
- Polished empty state and month context.

## Systematic review (remaining / recommended)

### Product & UX
- [ ] Edit expense; swipe-to-delete with undo.
- [ ] Category filter + monthly history (previous months).
- [ ] Recurring bills/reminders and due-date alerts.
- [ ] Income vs expense view and simple charts.
- [ ] CSV export/share.
- [ ] Multi-currency / locale-aware formatting (currently NGN default).

### Data & reliability
- [ ] Migrate to Room DB for scale and queries.
- [ ] Input validation hardening and decimal handling.
- [ ] Backup/restore.

### Quality
- [ ] Unit tests for month total/budget calculations.
- [ ] Instrumented UI tests (Espresso).
- [ ] Lint/static analysis (ktlint/detekt if migrated; Android lint).

### Store readiness
- [ ] App icon (adaptive mipmaps), proper theme colors, dark mode.
- [ ] Signing config + keystore instructions.
- [ ] Privacy policy (local-only data).
- [ ] Play Store Data Safety form + screenshots.
- [ ] Proguard/R8 rules review for release.

### Engineering
- [ ] Move to MVVM (ViewModel + Repository).
- [ ] Consider Kotlin migration for modern Android stack.
- [ ] CI build (Gradle) workflow.
