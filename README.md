# Job Tracker

A web app that tracks job applications, reminds you when to follow up, and marks an application as ghosted when a company goes quiet.

**Status: in progress.** The database table is built and tested, and the backend is next. There is no working app yet.

## Planned features

- Add, view, edit and delete applications, each with a status from Saved to Accepted
- Follow-up reminder 14 days after applying
- Automatic ghosting after 28 days without a response
- Finished applications are locked until they are reopened
- Due soon flag for saved jobs, and a warning when the same link is saved twice
- Sign-up and login, with each user seeing only their own applications
- Later: AI feedback on skills gaps, applications and interviews

## Tech stack

- **Backend:** Node.js and Express
- **Database:** Supabase (PostgreSQL)
- **Frontend:** HTML, CSS and JavaScript

## Design

- [DESIGN.md](DESIGN.md) covers the database, business rules, security and tickets.
- [docs/system-design.html](docs/system-design.html) is the architecture diagram. Download it and open it in a browser.

## How I used AI

I'm building this with Claude Code. I make the design decisions, and I review and test what it drafts. [CLAUDE.md](CLAUDE.md) has the rules I gave it.

- **My ideas:** locking finished applications until their status is changed back, auto-ghosting after interviews as well as applications, requiring an applied date when the status is Applied, and planning for a row-level security slowdown I ran into on a past project.
- **AI suggested, I chose:** keeping notes editable on finished applications, counting 28 days from the interview date, restarting the count when an application is reopened, and the due soon and duplicate link warnings.
- **My testing:** I inserted bad data, such as a minimum salary above the maximum, and checked that the right rule refused each row.
- **AI drafted:** the SQL script for the table, the architecture diagram, this README and the starter config files.
