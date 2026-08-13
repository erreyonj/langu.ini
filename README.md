# langu.ini

Spanish learning party deck: **Anki-style SRS** + **Catchphrase/Taboo** + **sentence builder**, wrapped in an MPC / modern CD-player SwiftUI shell.

## What’s in this repo

| Path | Purpose |
| --- | --- |
| [`ios/Languini/`](ios/Languini/) | SwiftUI iOS app (Xcode) |
| [`supabase/migrations/`](supabase/migrations/) | Postgres schema, RLS, seed SQL |

### Modes
- **Catchphrase / Taboo** — marquee prompt, type or speak, rule-based token match + taboo penalties
- **Sentence builder** — difficulty L0–L3 recipes from vocab/verbs; SM-2 SRS updates
- **Glossary** — browse vocab, verbs, and custom words
- **Add word** — append custom entries (local + Supabase when configured)

### Grading
- **Now:** `RuleBasedGrader` (normalize, tokenize, fuzzy match, partial credit)
- **Later:** `LLMAnswerGrader` stub (`Grading/LLMAnswerGrader.swift`) for a Supabase Edge Function — not enabled

## Security

1. **Rotate** any Supabase **secret / service-role** key that was pasted into chat or committed anywhere.
2. The iOS app must only use the **publishable / anon** key (`SUPABASE_ANON_KEY`).
3. Never put `sb_secret_*` or the service-role key in the client binary, xcconfig checked into git with real values, or Info.plist.

## Supabase setup

1. Open your Supabase project SQL editor (or use the CLI).
2. Run in order:
   - [`supabase/migrations/20260313210000_init_languini.sql`](supabase/migrations/20260313210000_init_languini.sql)
   - [`supabase/migrations/20260313210100_seed_content.sql`](supabase/migrations/20260313210100_seed_content.sql)
3. Copy **Project URL** and **anon / publishable** key into iOS secrets (below).

RLS is prototype-permissive (anon read on content; anon write on custom words / SRS / scores). Tighten when you add Auth.

## iOS setup (Mac + Xcode 15+)

```bash
cd ios/Languini
cp Secrets.example.xcconfig Secrets.xcconfig   # if needed
# Edit Secrets.xcconfig:
#   SUPABASE_URL = https://YOUR_PROJECT.supabase.co
#   SUPABASE_ANON_KEY = your_anon_key
open Languini.xcodeproj
```

- Select an iOS 17+ simulator or device, Run.
- Without Supabase configured, the app loads **bundled seed JSON** and still plays all modes.
- Mic + Speech permissions are requested when you tap the mic pad; keyboard always works.

Optional: regenerate the Xcode project on a Mac with [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```bash
cd ios/Languini && xcodegen generate
```

(`project.yml` is the source of truth if you prefer regenerating over the checked-in `pbxproj`.)

## Architecture sketch

```
UI (MPC shell) → Mode VMs → AnswerGrader + SRSScheduler
                         → ContentRepository → Seed JSON
                                             → Supabase PostgREST (anon)
```

Swap graders in `AppContainer` (`grader: RuleBasedGrader()` → `LLMAnswerGrader(isEnabled: true)` once an Edge Function exists).

## Tests

Unit tests live in `LanguiniTests` (grader + SRS). Run in Xcode with **⌘U**.

## Notes

- Single-player only; no multiplayer or push.
- Cloud/Linux agents can edit sources; **build & run on a Mac with Xcode**.
