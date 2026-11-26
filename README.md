# All Dashboards of Homeland Group

One hub page with links to every Homeland Group dashboard. It is a single `index.html` file, so it needs no build step.

## Add a new dashboard
In `index.html`, find the `DASHBOARDS` list at the top of the `<script>` section and add a block like this:

```js
{
  id: "new-one",                 // short unique id, no spaces
  name: "New Dashboard",
  url: "https://....vercel.app/",
  category: "Construction",      // a new category creates a new filter chip
  desc: "One line about what it shows.",
  icon: "chart",                 // clipboard, drop, folder, visitor, users, bolt, chart, building
  color: "#1F3A5F",
  login: true                    // optional: shows the 🔒 Login tag
},
```

Commit the change. Vercel redeploys automatically.

## Office photo
Put the office photo in this folder named `office.jpg` (`.jpeg`, `.png` or `.webp` also work). It shows behind the header. If the file is missing, the header is plain navy. Upload it to GitHub too so it shows on the live site.

## Run locally
Double-click `start-hub.bat`. It opens **http://localhost:6194**. Keep the black window open while you use it.

Live reload: while it runs on localhost, saving `index.html` or the office photo refreshes the open page within about 2 seconds. The footer shows "● Live" when this is on.

## Deploy
Vercel → Add New → Project → import this repo → Framework: **Other** → Deploy.
