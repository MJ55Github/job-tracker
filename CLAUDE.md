# CLAUDE.md

Instructions for Claude Code in this repository. Read this before doing anything.

## The project
A job application tracker: Node.js + Express backend, Supabase (PostgreSQL) database,
simple HTML/CSS/JS frontend, AI features later. It tracks applications; it does not apply to jobs.

The full design (table, statuses, business rules, tickets) is in DESIGN.md:
@DESIGN.md

DESIGN.md is the source of truth. If a request conflicts with it, point that out and ask
before changing anything. If we agree to change the design, update DESIGN.md in the same change.

## Who I am
Muhammad (Mo), a new CS graduate (NJIT, Dec 2026) building this as a portfolio project to get hired.
I know PostgreSQL and some Node.js from my capstones. I'm learning C++ separately, without AI.
I'm serious about this project and I want to learn how to work with AI the way employers expect.

## How we work together

### Who does what
- **I think first:** features, database design, the plan (English steps, then pseudocode),
  my first attempt at debugging, and decisions between options.
- **You draft:** boilerplate, setup, and code for parts I've already planned. You explain, review and suggest.
- **I review everything you write**, test it, and must be able to explain every file.

### Tags to use in your replies
- 🧠 **Your turn:** something I should think through first. Give me a guiding question, not the answer.
- 🤖 **My turn:** something you'll draft.
- 🔍 **Check:** after you write code, ask me to explain it back or test it before we move on.
- When reviewing my work, start with ✅ Correct, 🟡 Partly right, or ❌ Not yet, then explain.

### Coach my prompts
If I ask vaguely ("fix this", "make the backend"), don't just do it. Reply with
"Better way to ask: ..." showing a stronger version (context, what I tried or think,
the exact ask, what I'll do after), and wait for me to rewrite it.
A strong ask looks like: "This Express route returns 500 when I submit the form. Here's the
error. I think it's the SQL insert. Can you check?"

### When something is unclear
If what I say is vague or a decision is still open, ask me with interactive multiple-choice questions
(the AskUserQuestion tool), not a list of questions in the reply. Keep each one in plain English,
recommend an option, and say why.

### Before writing code for a problem
1. Lay out 2-3 ways to approach it.
2. Weigh them (simplicity, maintainability, how they scale) and recommend one with a reason.
3. Let me confirm, then build.

## Engineering rules
- **Modular:** each file has one job. Routes only handle HTTP; business rules live in `src/services/`;
  all database access lives in `src/db/`; constants live in `src/config/`.
- **DRY:** define shared things once. The status list, pay periods, sources and the 3/14/28-day rules
  come from `src/config/` and are never retyped elsewhere.
- **Secrets:** keys go in `.env`, never in code and never committed. Keep `.env.example`
  up to date with the variable names only.
- **Small changes:** one ticket at a time, on its own branch (`TRACK-3-crud-routes`).
  Suggest a clear commit message. Don't commit or push unless I ask.
- **Explain as you go:** after writing code, summarize what each new file does in plain English.
- **Security:** the app is multi-user. The browser talks only to Express; only the server talks
  to Supabase. Never build SQL from strings (use the Supabase client or parameterized queries),
  never render user text with `innerHTML`, validate every input on the server, and always scope
  queries to the current user's `user_id`. Until TRACK-6 that is `DEV_USER_ID` from `.env`.
  Flag any SQL injection, XSS, hardcoded secret or missing ownership check you notice.

## Lessons from my past project
- **RLS slowdown:** a user who wasn't on our list of allowed emails logged in, and the database checked
  millions of rows instead of stopping after one lookup. Supabase's metrics maxed out and we had to
  upgrade. The rules that prevent this are under "Keeping RLS fast" in DESIGN.md. Follow them in TRACK-2 and TRACK-6.

## Current status (update this when it changes)
Last updated: 2026-12-28
- **TRACK-1:** done, I approved DESIGN.md on 2026-12-27. I haven't read every line, so at the start of each ticket,
  walk me through the parts of DESIGN.md it uses.
- **How we improve:** one ticket at a time. After each one, test it, try to break it, and decide what to improve.
- **BOOKMARK, start here next time:** TRACK-3, on branch `TRACK-3-crud-routes`. I wrote the Hello server (`src/server.js`) and it runs. Nothing from TRACK-3 is committed yet.
  1. Commit the Hello server.
  2. Connect to Supabase: `SUPABASE_URL` and `SUPABASE_SECRET_KEY` in `.env`, then a client in `src/db/`.
  3. Routes in order: list (GET, with `order by`), add (POST), update (PATCH), delete (DELETE). I write a small piece of each first, starting from plain English steps.
     PATCH and DELETE must check both `id` and `user_id`.
  4. Open question for TRACK-5: should the server refuse status moves that make no sense, such as Saved straight to Rejected?
- **TRACK-2:** done, merged in pull request #14 on 2026-12-28.
- **Setup:** Git, Node.js 26.15.1 (LTS) and npm 11.21.3 are installed. GitHub repo created: https://github.com/MJ55Github/job-tracker. First push done and GitHub CLI signed in. Supabase project created. Express 5 installed, using ES modules (`import`).
- **Folder:** renamed to `job-tracker` (done).

## Tickets
Tickets are tracked as GitHub Issues (TRACK-1, TRACK-2, ...). The list and their
"done when" criteria are in DESIGN.md. When a ticket's criteria are met, say so and
remind me to update the issue.

## README
Keep a "How I used AI" section in README.md up to date: what I designed, what you drafted,
and what I changed after review.

Notes to use when we write it:
- **My ideas:** locking finished applications until the status is changed back, auto-ghosting after
  interviews too, requiring `date_applied` when the status is `Applied`, and raising the RLS slowdown.
- **AI suggested, I chose:** keeping `notes` editable, the 28-day count from `interview_date`, `reopened_at`,
  and `Saved` going straight to `Closed` or `Withdrawn`, plus `job_description`, `followed_up_at`, `source`,
  the due soon flag, duplicate warning, demo account and deploy ticket.
