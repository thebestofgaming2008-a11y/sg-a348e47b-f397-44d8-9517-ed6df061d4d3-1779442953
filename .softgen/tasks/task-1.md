---
title: Supabase client import fix
status: in_progress
priority: urgent
type: bug
tags:
  - preview
  - runtime
  - supabase
created_by: agent
created_at: 2026-05-15 16:20:10 UTC
position: 1
---

## Notes
The preview is failing with a runtime import error: `CurrencyContext.tsx` requests a named export `supabaseAnon` from `src/integrations/supabase/client.ts`, but that export is not available. Verify the actual exports and update the import or client module so the app loads again without introducing new mismatches elsewhere.

## Checklist
- [x] Inspect `src/contexts/CurrencyContext.tsx` and `src/integrations/supabase/client.ts` to confirm the import/export mismatch
- [x] Search the codebase for other `supabaseAnon` usages
- [x] Apply the smallest safe fix so all imports match the available client exports
- [ ] Run project error checks to confirm the preview can load again