# Job Application Tracker: Design

> Working name. Rename it when you pick a final name.

## Purpose
A web app that tracks the jobs I've found and applied to, so nothing slips through the cracks.
It reminds me when to follow up, marks applications ghosted automatically, and (later) uses AI
to coach me on what to improve.

**It tracks applications. It does not apply for me.** Each job has an "Open posting" link, I apply
on the company's site, then I update the status here.

## Scope

### MVP (build first)
- Multi-user: anyone can sign up, and each person sees only their own applications
  (built in stages: `user_id` column now, login and security in TRACK-6)
- Add, view, edit and delete applications (CRUD)
- Status tracking with a fixed set of statuses
- Follow-up flag at 14 days, auto-ghost at 28 days (Applied and Interviewing)
- Finished applications are locked except `status` and `notes`, and can be reopened
- "Due soon" flag for saved jobs, and a warning when the same link is saved twice
- Filters and basic stats (how many applied, interviewing, rejected...)

### Later (stretch tickets)
- **Skills gap:** AI reads saved job descriptions and lists the skills I'm missing most
- **Application review coach:** I summarize an application, AI points out gaps
- **Interview debrief coach:** after an interview, AI asks (with permission) how it went and gives feedback
- **Job search:** find jobs through a public API (e.g. USAJOBS, Adzuna) and save them with one click

## Tech stack
| Part | Tool | Why |
|---|---|---|
| Backend | Node.js + Express | Same as my Verdura capstone |
| Database | Supabase (PostgreSQL) | Postgres I already know, free, online |
| Frontend | HTML/CSS/JS first, React later if needed | Keep it simple until it works |
| AI | An AI API (e.g. Claude) | For the coach and skills gap features |
| Editor | VS Code | Standard for Node.js |
| Tickets | GitHub Issues + Projects | My "Jira", right next to the code |
| Deploy (March) | Docker on my Raspberry Pi | First DevOps project |

## Database

### Table: `applications`
| Column | Type | Null? | Default | Notes |
|---|---|---|---|---|
| `id` | bigint, identity | no | auto | Numbers itself 1, 2, 3... |
| `user_id` | uuid | no | | Foreign key to `auth.users(id)` (Supabase Auth), on delete cascade. Indexed. Who owns this application |
| `position` | text | no | | Job title. Can't be blank or only spaces (check constraint) |
| `company` | text | no | | Can't be blank or only spaces (check constraint). Later: could become `company_id` (FK to a `companies` table) |
| `location` | text | yes | | City/state |
| `is_remote` | boolean | no | false | Remote jobs are common enough to filter on |
| `salary_min` | numeric(10,2) | yes | | Dollars and cents, e.g. 70000 or 22.50. Must be greater than 0 (check constraint) |
| `salary_max` | numeric(10,2) | yes | | Dollars and cents. Must be greater than 0, and not below `salary_min` when both are filled in (check constraints) |
| `pay_period` | text | no | 'yearly' | 'yearly' or 'hourly' (check constraint) |
| `job_link` | text | yes | | URL to the posting. Not a foreign key: it points outside the database |
| `job_description` | text | yes | | Full text of the posting, pasted in. Kept in case the posting is taken down. Used by the skills gap feature |
| `source` | text | yes | | Where I found it: LinkedIn, Indeed, Handshake, Company site, Referral or Other (check constraint) |
| `deadline` | date | yes | | Many jobs have none |
| `date_saved` | date | no | current_date | Fills itself in |
| `date_applied` | date | yes | | Empty until I apply. Required when status is `Applied` (check constraint) |
| `resume_version` | text | yes | | Naming convention: `Resume_v1`, `Resume_v2`... |
| `status` | text | no | 'Saved' | Limited to the status list (check constraint) |
| `interview_date` | timestamptz | yes | | Date and time of the interview |
| `contact_name` | text | yes | | Recruiter or interviewer |
| `contact_email` | text | yes | | |
| `notes` | text | yes | | Anything else, including why it ended |
| `followed_up_at` | timestamptz | yes | | When I last followed up. Turns off the follow-up flag |
| `reopened_at` | timestamptz | yes | | Set by the server when a final application is moved back to an active status. Restarts the 14/28-day counts |
| `created_at` | timestamptz | no | now() | Bookkeeping |
| `updated_at` | timestamptz | no | now() | Bookkeeping, updated on every change |

### Design rules I followed
- **One column = one meaning.** Interview date has its own column instead of reusing deadline.
- **Store facts, calculate the rest.** "Days waiting" is not stored: it's today minus `date_applied`.
- **Numbers for things I sort or filter by.** Salary is a number, not "$70k".
- **Limit fixed choices.** Status, pay period and source use check constraints so typos can't get in.
- **Refuse the impossible, warn about the unlikely.** The database refuses values that can never be right, such as a negative salary. The app only warns about values that look like typos.
- **No date order rules.** Applying after the deadline, interviewing before formally applying, and saving a job after applying all really happen.

### Users (multi-user, staged)
- Users live in Supabase Auth's built-in `auth.users` table. We don't make our own users table.
- Every application has a `user_id` from day one, so the table never needs a redesign.
- **Before login exists (TRACK-2 to TRACK-5):** create one test user in the Supabase dashboard
  and put its id in `.env` as `DEV_USER_ID`. The server uses it for every request.
- **TRACK-6:** real sign-up and login replace `DEV_USER_ID`, and row-level security (RLS) policies are added
  so each user can only read and change rows where `user_id` is their own id.

### Future tables (not in MVP)
- `interviews`: one application → many interview rounds (one-to-many)
- `companies`: removes repeated company names, `applications.company_id` becomes a foreign key
- `resumes`: store resume files and pick one per application
- `coach_sessions`: saved AI feedback for the coach features

## Status flow
```
Saved -> Applied -> Interviewing -> Offer -> Accepted
                \           \         \
                 +-----------+---------+--> Rejected | Ghosted | Withdrawn | Closed
```
| Status | Meaning |
|---|---|
| Saved | Found it, haven't applied yet |
| Applied | Application sent |
| Interviewing | At least one interview scheduled or done |
| Offer | They made an offer |
| Accepted | I accepted the offer |
| Rejected | They said no, at any stage |
| Ghosted | No response for 28 days after applying or interviewing (set automatically) |
| Withdrawn | I pulled out (took another offer or lost interest) |
| Closed | The company closed or filled the position |

`Saved` can also go straight to `Closed` (posting is gone) or `Withdrawn` (lost interest) without applying.

## Business rules
1. **Follow-up flag:** status is `Applied`, 14+ days since `date_applied`, so show "Follow up". This is a flag, not a status.
   It turns off once `followed_up_at` is later than the date being counted from. Following up doesn't change the auto-ghost date.
2. **Auto-ghost:** set status to `Ghosted` when:
   - status is `Applied` and it's been 28+ days since `date_applied`, or
   - status is `Interviewing` and it's been 28+ days since `interview_date` (the latest round). Never if `interview_date` is empty or in the future.
   - `Offer` is never auto-ghosted. Change it by hand.
   - **Reopened applications:** if `reopened_at` is later than the date above, count from `reopened_at` instead. This applies to the follow-up flag too.
3. **Ending statuses** (Accepted, Rejected, Ghosted, Withdrawn, Closed) are final. The app stops flagging them and never changes their status.
   Only `status` and `notes` can be edited. To edit anything else, change the status back to an active one first.
   The server enforces this in `src/services/`. Deleting is still allowed.
4. **Privacy:** interview and coach details are personal. The app always asks before saving or sending them to an AI.
5. **Ownership:** a user can only see, edit or delete their own applications.
6. **Due soon flag:** status is `Saved` and `deadline` is today or within the next 3 days, so show "Due soon". This is a flag, not a status.
7. **Duplicate warning:** when saving a `job_link` the same user already has, warn but still allow it.
8. **Unusual salary warning:** warn, but still allow it, when yearly pay is under 30,000 or hourly pay is 1,000 or more. Both limits live in `src/config/`.

## Architecture and security
- **The browser talks only to the Express server. Only the server talks to Supabase.**
  Database keys stay on the server and never reach the browser.
- **SQL injection:** never build SQL by gluing strings together. Use the Supabase client or
  parameterized queries, so user input is always treated as data.
- **Cross-site scripting (XSS):** never put user text into the page with `innerHTML`.
  Use `textContent` (or a framework that escapes for us), and validate input on the server.
- **Input validation:** the server checks every field (required fields, allowed statuses,
  valid dates and emails, sensible lengths) before saving.
- **Authentication (TRACK-6):** Supabase Auth for sign-up and login, the server checks the
  user's token on every request, and RLS in the database as a second layer of protection.
  The server passes the user's token to Supabase, because the secret key bypasses RLS.
- **RLS timing:** turned on in TRACK-2 with no policies (only the server's secret key gets in), policies added in TRACK-6.
- **Keeping RLS fast:** a policy is checked against every row a query touches, so keep it cheap:
  - Compare `user_id` to `(select auth.uid())`, not bare `auth.uid()`, so the id is looked up once per query, not once per row.
  - No lookups in other tables (such as a list of allowed emails) inside the policy.
  - Keep the index on `user_id`, and still filter by `user_id` in the server's queries.
  - Limit policies to logged-in users with `to authenticated`.
  - Turn away users with no access before any query runs: Express returns 401 if the token is missing or invalid.
  - Test the worst case, a user who owns no rows. It should be fast, not scan the whole table (check with `explain analyze`).
- **Secrets:** `.env` only, never committed.

## Engineering principles
- **Modular:** each file has one job (routes, database access, business rules, AI are separate).
- **DRY:** shared logic lives in one place. For example, the status list and the day limits (3, 14 and 28) are defined once and used everywhere.
- **Config, not hardcoding:** secrets (Supabase keys, AI key) go in a `.env` file that is never committed.
- **Small commits on branches:** one branch per ticket, e.g. `TRACK-3-crud-routes`.

### Planned folder structure (first draft)
```
job-tracker/
├── src/
│   ├── server.js          # starts Express
│   ├── routes/            # URL endpoints only
│   ├── services/          # business rules (follow-up, ghosting)
│   ├── db/                # all Supabase/SQL access
│   └── config/            # status list, day limits, env loading
├── sql/                   # database scripts, run in order in the Supabase SQL Editor
├── public/                # HTML, CSS, front-end JS
├── .env.example           # names of the secrets, no real values
├── DESIGN.md
└── README.md
```

## Tickets
| ID | Ticket | Done when |
|---|---|---|
| TRACK-1 | Design the database | This document is reviewed and approved |
| TRACK-2 | Create the table in Supabase | Table exists with all columns, constraints and the `user_id` foreign key; RLS on with no policies; test user created; 3 sample rows inserted and queried |
| TRACK-3 | Express server + CRUD routes | Can add, list, update and delete applications for `DEV_USER_ID`, with server-side validation |
| TRACK-4 | Applications page | Table view with dropdowns for status, source and pay period (choices come from `src/config/`), and an "Open posting" button; user text shown safely (no `innerHTML`) |
| TRACK-5 | Business rules | Follow-up flag at 14 days (turns off after following up), due soon flag, duplicate link warning, unusual salary warning, auto-ghost at 28 days (Applied and Interviewing), final statuses locked except `status` and `notes`, tested |
| TRACK-6 | Authentication and security | Sign-up and login with Supabase Auth; server checks tokens; RLS policies added; user A cannot see user B's rows (tested) |
| TRACK-7 | Filters, stats, README | Filter by status, counts per status and per source, README with screenshots |
| TRACK-8 | Skills gap (AI) | Paste a job description, get matched skills and gaps |
| TRACK-9 | Application review coach (AI) | Summarize an application, get specific feedback |
| TRACK-10 | Interview debrief coach (AI) | Asks permission, then gives feedback on how an interview went |
| TRACK-11 | Job search (stretch) | Search a public jobs API and save a result to the tracker |
| TRACK-12 | Demo account | After TRACK-6: a recruiter can try the app with fake data without signing up; the data resets regularly; no real data or AI spending |
| TRACK-13 | Deploy (March) | App runs in Docker on my Raspberry Pi, reachable over HTTPS, secrets kept out of the image |

**Before the AI tickets:** set a monthly spending limit on the AI account. TRACK-2 to TRACK-7 cost nothing.

## How I build this (working rules)
- **I think first:** features, design, plan (English, then pseudocode), first debugging attempt, decisions.
- **AI drafts:** boilerplate and code for parts I've already planned, explanations, reviews.
- **I review everything** like a pull request, test it, and can explain every file.
- **How I used AI** gets its own section in the README.
