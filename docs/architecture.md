\# JAN-SAMVAD Architecture (Supabase)



\## System Flow



\## Why Supabase?



Supabase replaces a custom backend. It provides:

\- \*\*PostgreSQL database\*\* — volunteers, cases, knowledge\_base

\- \*\*Authentication\*\* — volunteer ID + PIN login (no OTP)

\- \*\*Auto REST API\*\* — the Flutter app talks to it directly

\- \*\*Row Level Security (RLS)\*\* — each volunteer sees only their own cases

\- \*\*Hosting\*\* — no separate server to manage



\## Components



\### Supabase (`supabase/`)

\- `01\_setup.sql` — tables, functions, and security policies

\- `02\_knowledge\_base.sql` — \*\*CORE IP\*\*: issue → portal mapping + SOPs

\- `README.md` — dashboard setup steps



\### Mobile App (`mobile\_app/`)

\- `config.dart` — Supabase URL + anon key

\- `supabase\_service.dart` — auth + database calls

\- `ocr\_service.dart` — ML Kit text recognition + form parsing

\- `main.dart` — Login screen

\- `home\_screen.dart` — Dashboard + bottom navigation

\- `scan\_screen.dart` — Camera → OCR → review → save

\- `cases\_screen.dart` — Date-filtered case list

\- `reminders\_screen.dart` — Due follow-ups



\## IP Protection Strategy



The Knowledge Base (issue → government portal mapping + Hindi SOPs) is the

core intellectual property. It is protected by:

1\. Storing it in a \*\*Supabase table\*\* with \*\*no direct read access\*\* (RLS denies it).

2\. Accessing it \*\*only\*\* through `security definer` PostgreSQL functions

&#x20;  (`submit\_case`), which run server-side.

3\. The mapping logic therefore \*\*never ships inside the mobile app\*\*.



\## Setup Instructions



See `supabase/README.md` for the full step-by-step dashboard guide.



\## Security Notes



\- Volunteer PINs are never stored or transmitted in plaintext beyond Supabase Auth.

\- Row Level Security ensures volunteers can only read/update their own cases.

\- Cases can only be created via the `submit\_case` function (no direct inserts).

\- Privacy filter: never record Aadhaar/bank/OTP details from the form.

