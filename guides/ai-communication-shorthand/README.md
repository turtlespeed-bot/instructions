---
spec: 1
id: ai-communication-shorthand
title: AI communication shorthand
summary: Short codes and plain names for asking an AI agent for furniture design work and website changes in fewer words, such as "VF WT 3C" for three concept sketches of a Victorian futurism work table.
status: draft
created: 2026-12-15
updated: 2026-12-19
tags: [communication, shorthand, glossary, website, furniture, machines]
platforms: [any]
sections:
  - n: 1
    title: How to use it
    platform: any
    scripts: []
  - n: 2
    title: Design codes
    platform: any
    scripts: []
  - n: 3
    title: Build and option codes
    platform: any
    scripts: []
  - n: 4
    title: Piece codes
    platform: any
    scripts: []
  - n: 5
    title: What to make
    platform: any
    scripts: []
  - n: 6
    title: How to work
    platform: any
    scripts: []
  - n: 7
    title: Website pages
    platform: any
    scripts: []
  - n: 8
    title: Website parts
    platform: any
    scripts: []
  - n: 9
    title: Examples
    platform: any
    scripts: []
  - n: 10
    title: Adding or changing a code
    platform: any
    scripts: []
  - n: 11
    title: Shop machines
    platform: any
    scripts: []
---

# AI communication shorthand

## Overview

A shared set of short codes and plain names for a furniture maker and the AI agent that helps with the designs and the website. The person types fewer words, and the agent knows exactly what is meant without asking.

- **The person:** writes a request with the codes below, in any order, mixed with plain words where that is easier.
- **The agent:** reads this guide first, expands every code before starting, says in one line how it read the request, and asks only when a code is missing or two readings are possible.

Nothing here runs on a machine, so this guide has no scripts. Codes are not case sensitive: `vf wt` and `VF WT` mean the same.

## 1. How to use it

A request is built from up to six parts. Only the first two are needed, and the order does not matter.

| Part | Answers | Example | Section |
| --- | --- | --- | --- |
| Design | Which look | `VF` | 2 |
| Piece | Which piece of furniture | `WT` | 4 |
| Build or option | Which collection, size or add-on | `PW` | 3 |
| What to make | Which output | `CL` | 5 |
| How to work | How far to take it | `3C` | 6 |
| Machine | Which shop machine does the job | `F2U` | 11 |

1. Write the design and the piece: `VF WT` is the Victorian futurism work table.
2. Add what is wanted: `VF WT CL` asks for its cut list.
3. Add how to work when it matters: `VF WT 3C` asks for three concept sketches to pick from before anything is built.
4. Use plain words for anything that has no code. A code never has to be used.

When a request leaves a part out, the agent uses the standing rule for that part (section 6, "Defaults") and says so.

## 2. Design codes

A design is the look of a piece.

| Code | Design | In a few words |
| --- | --- | --- |
| `YB` | Yeobaek | Korean influenced, clean lines, top floats on a shadow gap. File names and page addresses still use its first name, `shadowline` |
| `VF` | Victorian futurism | One working mechanism on show per piece, and it does a job. Never called "steampunk" |
| `OE` | Over Engineered | Bolted modules: bolts, cross dowels and threaded inserts |
| `RB` | Robust | Plywood with bare edges, proud black bolts, a cross brace |
| `SK` | Stack | Modular blocks on a grid, joined by studs |
| `SG` | Singular | One-off pieces, each its own design, made once |

`ALL` in place of a design means every design that has that piece.

## 3. Build and option codes

| Code | Means |
| --- | --- |
| `EL` | Elemental collection: starts in plywood with simple hardware, then the wood and each component can be upgraded |
| `IND` | Industrial collection (retired; Robust took its place) |
| `UP` | An upgrade: any choice in a picker above the included one |
| `PW` | Powered add-on: electronics built into the piece |
| `PW?` | Say whether a Powered add-on would fit this piece, and what it would do |
| `MAN` | Manual version of something that also comes Powered |
| `S` `M` `L` | Small, medium, large, on pieces that come in sizes |
| `KIT` | Kitchen cabinets. `KIT EL` is the Elemental kitchen, `KIT CUS` is Custom. Kitchens are quote-based |
| `WIN` | Windows: powered blinds and shutters |
| `MP` | Maker's plate: the numbered black anodized aluminum plate on every piece, marked on the laser (`F2U`) |
| `HW` | Hardware. The standing rule is one metric set (M4, M6, M8 and flanged threaded inserts) on every piece |

## 4. Piece codes

| Code | Piece |
| --- | --- |
| `DT` | Dining table |
| `BN` | Bench |
| `WB` | Woodworking bench |
| `WT` | Work table |
| `C10` | Ten-drawer cabinet |
| `C3` | Three-drawer cabinet |
| `APO` | Apothecary cabinet (`APO S`, `APO M`, `APO L`) |
| `SC` | Secret cabinets. `SC-T` is the second turn cabinet, `SC-L` is the sash lift console |
| `RPS` | Resin printing station |
| `BPC` | Backup power cabinet |
| `SOFA` `LOVE` `ARM` `REC` | Sofa, loveseat, armchair, recliner. `SET` is all four |
| `DB` | Dog bed |
| `CB` | Cat bed |
| `SP` | Cat scratch pad |
| `CT` | Cat tree |
| `CST` | Cat side table |
| `WL` | Window lookout |
| `PC` | Pet crate |
| `PETS` | Every pet piece |
| `TEA` `BOX` `CAN` | Tea stand, keepsake box, candle blocks (the small pieces) |

A design code and a piece code together name one piece: `YB APO L` is the large Yeobaek apothecary cabinet, `OE PC` is the Over Engineered pet crate.

## 5. What to make

| Code | Output |
| --- | --- |
| Sketches | Concept sketches have no output code: write `3C` (section 6) |
| `DWG` | Drawing: the assembled picture of the piece |
| `EXP` | Exploded view: the piece coming apart into numbered parts |
| `CU` | Close-up: the round zoomed drawing of a mechanism |
| `PG` | Piece page: the piece's own page on the site |
| `CARD` | Item card: the piece's card in its group on Home and the Furniture page |
| `ATC` | Add to cart on the piece page |
| `CL` | Cut list |
| `STL` | 3D print files: one assembled STL and one per part, named to match the cut list, at 1:12 unless a scale is given (`STL 1:8`) |
| `MODEL` | `CL` and `STL` together, both made from one parametric model |
| `COST` | The piece's entry in the piece cost calculator |
| `FULL` | Everything a new piece gets: its own group, `CARD`, `PG` with `DWG` and `EXP`, and `ATC` |
| `GLO` | Add the new words to the website glossary |

## 6. How to work

| Code | Means |
| --- | --- |
| `3C` | Show three concept sketches first and wait for a pick. Any number works: `5C` |
| `#2` | The pick: "go with number 2". `#2+` means number 2 with the changes that follow |
| `LIVE` | Publish to the live site |
| `TEST` | Put it on the test page only, not on the public pages |
| `HOLD` | Build it but do not publish; show it first |
| `SAVE` | Make a save point: a named state of the site that can be gone back to |
| `BACK` | Go back to a save point or undo the last change. `BACK 1` is save point 1 |
| `LIKE` | Do it the way another piece does: `RB C3 LIKE YB C3` |
| `?` | A question only. Answer it and change nothing |
| `SAME` | Same request as last time, for the piece that follows |

Defaults, used when a request leaves the part out:

- No design: Yeobaek.
- No collection: every collection the design is sold in.
- A new piece with no output named: `FULL`, plus a line answering `PW?`.
- A cut list always comes with its STL files (`MODEL`).
- No `HOLD` or `TEST`: changes are published.

## 7. Website pages

A page is one address on the site.

| Code | Page |
| --- | --- |
| `HOME` | Home page |
| `FURN` | Furniture page |
| `PP` | Piece page. With a piece: `VF WT PP` |
| `KIT` | Kitchens page |
| `WIN` | Windows page |
| `WS` | Workshop page |
| `CNC` | CNC services page |
| `3DP` | Resin 3D printing page |
| `SHOP` | Shop (shirts) |
| `PWP` | Powered page |
| `CART` | Cart page |
| `TEST` | Test page |

## 8. Website parts

These names are already short, so they have no codes. Use the plain word.

Sizes and places:

| Word | Means |
| --- | --- |
| Section | A full-width band of a page, stacked top to bottom |
| Row | A line inside a section, with a title on the left and cards to the right |
| Group | A titled set of cards for one piece type, such as Tables or Cabinets |
| Card | A box holding one thing: a piece, a collection, a shirt |
| Above, below | Order on the page, top to bottom |
| Left column, right column | The two sides of a piece page |
| Light band, dark band | A section's background |

On every page:

| Word | Means |
| --- | --- |
| Header | The dark strip across the top |
| Logo | Top left of the header; goes to Home |
| Menu | The links in the header |
| Quote button | The button in the header that asks for a quote |
| Cart icon | Far right of the header, with a count |
| Breadcrumbs | The small trail at the top of inner pages |
| Page hero | The dark band with a big title at the top of an inner page |
| Footer | The dark strip at the bottom |

On Home:

| Word | Means |
| --- | --- |
| Hero | The big dark band at the top |
| Headline | The large line of text in the hero |
| Lead text | The paragraph under the headline |
| Hero buttons | The buttons under the lead text |
| Hero art | The drawing in the hero |
| Section label | The small spaced capitals that name a section |
| "All" link | Top right of a section; goes to that section's page |
| Item card | One card per piece in a group: drawing and name |
| Panel | A dark box inside a section, such as the CNC panel |

On a piece page:

| Word | Means |
| --- | --- |
| Drawing | Top left: the assembled picture |
| "How it goes together" box | Under the drawing; holds the exploded view |
| Slider | Under the exploded view: together to apart |
| What moves box | Under the drawing on pieces with a mechanism; holds the close-up and its numbered parts |
| Eyebrow | The small line above the title that names the design |
| Piece title | The big name in the right column |
| Price and lead time | Under the title |
| Picker | Any choice on the page. Collection picker, Size picker, Wood picker, Metal picker, and one component picker each for slides, pulls and wedges |
| Swatch | A round color button in a wood or metal picker |
| Specs list | Size, build, hardware and so on |
| Options box | The checkboxes above the button, such as the Powered add-on |
| "For the curious" dropdown | The opening box that shows the wiring of a Powered add-on |

The full glossary, with every part of every page and labeled pictures, is kept with the website's own files at `docs/glossary.md`. That file stays the place where new website words are added; this guide carries the short version.

## 9. Examples

| Short | Long |
| --- | --- |
| `VF desk 3C` | Show me three concept sketches of a desk in the Victorian futurism design, and wait for my pick before building anything |
| `#2+ thinner top` | Go with concept number 2, but make the top thinner |
| `YB desk FULL` | Add a desk in Yeobaek: its own group, an item card, a piece page with a drawing and an exploded view, and Add to cart. Say whether a Powered add-on would fit |
| `RB C3 MODEL` | Make the cut list for the Robust three-drawer cabinet and export the 1:12 STL files from the same model |
| `ALL DT COST` | Add every design's dining table to the piece cost calculator |
| `YB TEA MP F2U?` | Can the laser mark the maker's plate for the Yeobaek tea stand? Answer only |
| `RPS drawer pulls F4 1:1` | Design the resin printing station's drawer pulls to print full size on the Form 4 |
| `VF WT PW?` | Would a Powered add-on fit the Victorian futurism work table? Answer only |
| `HOME: Shop section above Singular` | On the Home page, move the Shop section above the Singular section |
| `APO PP: add cherry to Wood picker, HOLD` | On the apothecary cabinet's piece page, add cherry to the wood picker, and show me before publishing |
| `OE PC LIKE YB PC, S M L` | Make the Over Engineered pet crate come in the same three sizes as the Yeobaek one |
| `SAVE then HOME hero art = VF WB` | Make a save point, then use the Victorian futurism woodworking bench as the hero art on Home |
| `BACK 1?` | What would going back to save point 1 undo? Answer only, change nothing |

## 10. Adding or changing a code

1. A new design, piece or page gets a code the first time it comes up. The agent proposes one, uses it in its reply next to the full name, and adds it to the right table here.
2. Keep codes to two to four characters, and never reuse a retired one.
3. If a code could be read two ways, the full name wins and the agent asks.
4. When a name changes, keep the code and change the name beside it, so old messages still read correctly.
5. New website words still go in the full website glossary first; add them to section 8 only if they come up often.

## 11. Shop machines

A machine code names the machine that does the job, so a design is sized and drawn for it. Sizes marked "to confirm" are estimates until the machine is measured.

Cutting and dust:

| Code | Machine | Key specs |
| --- | --- | --- |
| `SWF` | Laguna Swift CNC router | 5 x 10 ft vacuum table. Machine 144 x 90 x 58 in, about 2,600 lb. Cuts plywood, MDF, hardwood and plastic sheet; no metals |
| `VP` | Vacuum pump for the CNC table | Separate from the machine. Size to confirm |
| `CF3` | Laguna C\|Flux:3 cyclone dust collector | 3 HP, 220 V single phase, 8 in inlet, 46 gallon drum, about 373 lb, about 48 x 28 x 89 in |
| `MS` | Bosch GCM12SD 12 in glide miter saw | 32 3/8 x 26 1/2 x 27 in, 65 lb. Needs no room behind it |
| `TS` | Table saw | Brand not chosen. Planned as a cabinet saw with a 52 in rip fence |
| `RT` | Router table | Built into the miter saw station |

Laser:

| Code | Machine | Key specs |
| --- | --- | --- |
| `F2U` | xTool F2 Ultra laser | Two lasers in one: 60 W MOPA fiber for metal (black and colour marks on stainless and anodized aluminum) and 40 W blue diode for wood and leather. Marks 8.6 x 8.6 in (220 x 220 mm). Machine 11.6 x 16.9 x 20.5 in, 47 lb |
| `ASC` | xTool Auto Streamline Conveyor | Runs under the laser for batches and long parts: marking area becomes 8.6 x 19.7 in (220 x 500 mm). 39.4 x 11.4 x 3.5 in |
| `AP2` | Smoke purifier for the laser | Planned: xTool SafetyPro AP2, 11.4 x 19.3 x 21.3 in |

Resin 3D printing:

| Code | Machine | Key specs |
| --- | --- | --- |
| `F4` | Formlabs Form 4 resin printer | Build volume 7.9 x 4.9 x 8.3 in (200 x 125 x 210 mm). Machine 15.7 x 14.5 x 21.9 in, 33.2 in with the cover open. Fit clearance 0.10 mm per side |
| `FS1` | Form Studio 1 resin printer | Second printer. 13.5 x 12.4 x 19.8 in, 31.1 in with the cover open, 32 lb |
| `FW` | Form Wash | 12.4 x 11.5 x 15.9 in, 28.1 in with the lid open |
| `FC` | Form Cure | 13.3 x 15.9 x 14.6 in |

How the codes are used:

1. A machine code after a piece or part means "make it on this machine": `MP F2U` is the maker's plate marked on the laser.
2. `STL` already means a 1:12 print on `F4`. Write `F4 1:1` for a part printed full size, and keep it inside the build volume or split it.
3. Flat parts are nested for `SWF` on 5 x 10 ft sheets unless 4 x 8 is named.
4. A design that will not fit a machine's working size is said so before anything is drawn.
5. `CNC` and `3DP` stay the page codes (section 7). `SWF`, `F2U` and `F4` are the machines themselves.

## Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| The agent built something when only a sketch was wanted | No `3C` or `HOLD` in the request, so the default applied | Add `3C` to pick from sketches, or `HOLD` to see it before it is published |
| The agent made the piece in the wrong design | No design code, so it used Yeobaek | Put the design code first |
| `KIT`, `WIN` or `TEST` was read as the wrong thing | They name both a product or way of working and a page | Add `page` after the code when the page is meant |
| A part came back too big for the machine | No machine code, so it was not checked against a working size | Add the machine code (section 11), or ask with `?` whether it fits |
| A code is not in this guide | It is new | Write the full name once; the agent adds a code under section 10 |
