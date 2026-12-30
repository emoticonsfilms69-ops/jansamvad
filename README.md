\# JAN-SAMVAD



> Offline-to-Online Civic Grievance Routing System for Uttar Pradesh Wards



JAN-SAMVAD bridges the gap between citizens and government services. Volunteers

collect grievances on a physical A4 form, scan them with a mobile app, and the

system automatically identifies the issue, maps it to the correct government

department, and tracks resolution via SLA and follow-up reminders.



\## Core Features



\- 📷 \*\*Form Scanning\*\* — OCR reads handwritten Hindi/English offline forms

\- 🧠 \*\*Knowledge Base\*\* — Maps issues to UP government portals + required documents

\- ⏱️ \*\*SLA Tracking\*\* — Auto-calculated deadlines per issue type

\- 🔔 \*\*Follow-up Reminders\*\* — Never miss a citizen's case

\- 📤 \*\*Date-based Export\*\* — CSV reports for any date range

\- 🔐 \*\*No-OTP Login\*\* — Volunteer ID (E2027-XXXX) + PIN authentication



\## Target Regions



| District   | Wards |

|------------|-------|

| Basti      | 25    |

| Gorakhpur  | 80    |



\## Privacy \& Consent



This system \*\*never\*\* stores Aadhaar numbers, bank account numbers, passwords,

PINs, or OTPs. Citizen consent is captured via physical signature or thumb

impression on the form. Registration does not guarantee approval of any

government benefit.



\## Tech Stack



| Layer     | Technology                          |

|-----------|-------------------------------------|

| Backend   | Python, FastAPI, SQLAlchemy         |

| Database  | PostgreSQL (prod) / SQLite (dev)    |

| Mobile    | Flutter (Android + iOS)             |

| OCR       | Google ML Kit (Devanagari script)   |

| Hosting   | Render.com                          |



\## Repository Layout



\- `backend/` — FastAPI server, database models, knowledge base

\- `mobile\_app/` — Flutter volunteer application

\- `docs/` — Architecture notes and the offline A4 form



\## Quick Start



See `docs/architecture.md` for full setup instructions.



\## License



Proprietary — All rights reserved. Patent pending.

