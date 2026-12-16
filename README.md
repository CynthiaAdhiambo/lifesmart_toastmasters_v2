# LifeSMART Toastmasters — Meeting Agenda

A responsive agenda website for LifeSMART Toastmasters, with an admin area for the club officers.

**Public site**
- The next published meeting: theme, date, time, venue, Word of the Day, and the agenda.
- One or more **sessions** per day, each shown as a **table** (regular meeting) or as **timeline cards** (charter / special events).
- **Posters** for each session or the whole day, viewable full size. On phones they appear above the agenda.
- The club's sponsors, mentors, leadership team and mission.

**Admin area** (`#admin`, or the **Admin** link in the footer)
- **Meetings**: create from the regular template or copy any past meeting; edit details, sessions and agenda items; upload posters; publish/unpublish. Past agendas are listed here.
- **Role tracker** (for the VP Education): last speech and last time in each role per member, who is due for a speech, and who has waited longest for each role.
- **Members**: club members (tracked) and guests/dignitaries (not tracked).
- **Club settings**: club details, logos, sponsors, mentors, leadership team.

Built with React + Vite + Tailwind, with **Supabase** for the database, admin login and image storage.

---

## Branches

| Branch | Purpose |
|---|---|
| `dev` | Day-to-day changes. Every push gets its own Vercel **preview** link to check. |
| `main` | The live site. Merge `dev` → `main` with a pull request when a change is ready. |

---

## 1. Set up Supabase (once)

1. Create a free project at <https://supabase.com>.
2. **SQL Editor → New query**: paste all of `supabase/schema.sql`, then **Run**.
   It creates the tables, the security rules (only the admin can change anything) and a `posters` storage bucket for posters and logos.
3. New query: paste `supabase/seed.sql` and **Run**. This loads the club settings, members and the first two agendas.
4. **Authentication → Users → Add user → Create new user**
   - Email: `admin@lifesmart-toastmasters.org`
   - Password: choose a **new, strong** password and keep it private
   - Tick **Auto Confirm User**
5. **Authentication → Sign In / Providers**: turn **off** "Allow new users to sign up".

On the website's login screen, type the username **`admin`** and that password.

> To use a different admin e-mail, change it in three places: the user in step 4, the `insert into public.admins` line in `schema.sql` (re-run it), and `VITE_ADMIN_EMAIL` below.

## 2. Deploy on Vercel

1. Sign in at <https://vercel.com> with GitHub → **Add New… → Project** → import `lifesmart_toastmasters_v2`.
2. Vercel detects **Vite**. Leave the defaults (build `npm run build`, output `dist`).
3. Open **Environment Variables** and add (values from Supabase → **Project Settings → API**):

   | Name | Value |
   |---|---|
   | `VITE_SUPABASE_URL` | Project URL, e.g. `https://abcd1234.supabase.co` |
   | `VITE_SUPABASE_ANON_KEY` | the **anon / public** key (never the service_role key) |
   | `VITE_ADMIN_EMAIL` | `admin@lifesmart-toastmasters.org` |

4. **Deploy**. You'll get an address like `lifesmart-toastmasters-v2.vercel.app`.
5. **Settings → Git**: the production branch should be `main`. Pushes to `dev` then create preview deployments only.
6. Open the site, add `#admin` to the address, sign in, and upload the posters.

Changed an environment variable later? **Deployments → ⋯ → Redeploy** — the values are built into the site.

Custom domain: **Settings → Domains** → add the club's domain and follow the DNS instructions shown.

## 3. Run it on your computer

```bash
cp .env.example .env      # then fill in the three values
npm install
npm run dev               # http://localhost:5173
```

## Logos

The LifeSMART and Toastmasters International logos are built in (`public/logos/`). An admin can swap either one under **Admin → Club settings → Logos** without touching the code. `public/og-image.jpg` is the picture shown when the link is shared on WhatsApp or social media.

## Project layout

```
public/                     logos, favicon, link-preview image
src/lib/types.ts            data model (Meeting → Sessions → Items, Posters, Members, Settings)
src/lib/roles.ts            role list and which roles the tracker follows
src/lib/history.ts          role history and "who's due" logic
src/lib/backend/supabase.ts all database, login and upload calls
src/lib/image.ts            shrinks large photos before upload
src/pages/PublicMeeting.tsx the public agenda page
src/pages/admin/            Meetings, MeetingEditor, Members, RoleTracker, Settings
supabase/schema.sql         tables, security rules, storage bucket
supabase/seed.sql           starting data (regenerate with: npm run seed:sql)
scripts/seed-data.mjs       the starting data in readable form
```
