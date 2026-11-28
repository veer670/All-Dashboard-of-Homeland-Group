# All Dashboards of Homeland Group

One hub page with links to every Homeland Group dashboard. It is a single `index.html` file, so it needs no build step.

## Add, edit or remove a dashboard
Works on the live site and on localhost.
1. Click **+ Add** (top right) to add a dashboard, or **Manage** to edit, move (‹ ›) or remove cards.
2. Enter the hub **admin password** once (it is remembered until you close the tab).
3. Fill the form and click **Save dashboard**. It is live for everyone straight away.
   Other people see it the next time the page refreshes (it also re-checks every minute).

The list is stored online in the Supabase project used by the Visitor app (table `hub_dashboards`).
One-time setup: run `supabase-hub.sql` in Supabase > SQL Editor. That file holds the first admin
password, so it is kept out of GitHub (.gitignore). Change the password any time with the 🔑 button
in Manage mode. If the online list is unavailable, the hub falls back to `dashboards.json`.

## Fallback list (advanced)
`dashboards.json` is only used if the online list cannot be loaded. Each entry looks like this:

```json
{
  "id": "new-one",
  "name": "New Dashboard",
  "url": "https://your-dashboard.vercel.app/",
  "category": "Construction",
  "desc": "One line about what it shows.",
  "icon": "chart",
  "color": "#1F3A5F",
  "login": true
}
```
- `id`: short unique name, no spaces
- `category`: a new name creates a new filter tab
- `icon`: clipboard, drop, folder, visitor, users, bolt, chart or building
- `login`: true shows the 🔒 Login tag (optional)

Commit and push the change. Vercel redeploys automatically.

## Office photo
Put the office photo in this folder named `office.jpg` (`.jpeg`, `.png` or `.webp` also work). It shows behind the header. If the file is missing, the header is plain navy. Upload it to GitHub too so it shows on the live site.

## Run locally
Double-click `start-hub.bat`. It opens **http://localhost:6194**. Keep the black window open while you use it.

Live reload: while it runs on localhost, saving `index.html`, `dashboards.json` or the office photo refreshes the open page within about 2 seconds. The top bar shows "● Live" when this is on.

## Deploy
Vercel → Add New → Project → import this repo → Framework: **Other** → Deploy.
