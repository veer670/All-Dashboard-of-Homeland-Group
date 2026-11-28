# All Dashboards of Homeland Group

One hub page with links to every Homeland Group dashboard. It is a single `index.html` file, so it needs no build step.

## Add, edit or remove a dashboard (easy way)
1. Start the hub on your PC (`start-hub.bat`) and open http://localhost:6194
2. Click **Manage** (top right). Use **+ Add dashboard** to add a new one, or the
   **Edit**, **‹ ›** (move) and 🗑 (remove) buttons on any card.
3. Click **Save dashboard**. The list is saved in `dashboards.json`.
4. Publish it to the live site:
   ```
   git add .
   git commit -m "Update dashboards"
   git push
   ```
The **Manage** button only shows on localhost, so nobody can change the live site from the browser.

## Add a dashboard by hand (advanced)
Add a block like this to `dashboards.json`:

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
