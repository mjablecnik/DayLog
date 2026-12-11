# DayLog Office module: design reference

The visual reference of spec `008-office-module`, agreed with Martin on 2026-12-11: Calendar and Notes merge into one
Module „Kancelář“ (Office) with the pages Kalendář and Poznámky, and the Drawer section „Organizace“ becomes
„Kancelář“. Where a render and the spec differ, the spec wins.

```
.design/office-preview/
├── README.md     this file
├── index.html    review page with the four mockups (light/dark toggle, Czech)
├── render.mjs    regenerates renders/ from index.html
└── renders/      PNG of every mockup, dark/ and light/, 2.7x
```

Regenerate after editing `index.html` (Chromium is pre-installed, never run `playwright install`):

```bash
NODE_PATH=../WorkLog/node_modules node .design/office-preview/render.mjs
```

| Render | Screen |
|---|---|
| `01-drawer` | Drawer with the section „Kancelář“ |
| `02-launcher` | Module launcher after spec 008: three tiles, Kancelář full width |
| `03-launcher4` | Module launcher after spec 009: four tiles with Energie |
| `04-calendar` | Calendar in the Office module, bottom bar with Kalendář and Poznámky tabs |

The Settings row of the launcher is drawn approximately; in the app it stays the existing Grouped_List row with a
chevron.
