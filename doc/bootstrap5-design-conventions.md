# Bootstrap 5 Design Conventions

This document is the standalone copy of the Phase 8 design conventions from `bootstrap5-migration-plan.md`; the migration plan retains the same section for historical/task context.

#### Buttons

Bootstrap 5.0.2 is vendored as **precompiled CSS** (`digivol.css` requires
`compile/bootstrap-5.0.2/css/bootstrap.css`). Bootstrap's Sass variables are therefore not configurable, and
`@extend .btn-sm` will not work. All button theming is an override layer in `scss/modules/_buttons.scss`, which loads
after bootstrap.css. Colour tokens live in `scss/base/_variables.scss`.

Note `scss/bootstrap/_variables.scss` is a Bootstrap 3 leftover that feeds only our own SCSS. Do not reference it in new
code (`$brand-primary` there is the old BS3 blue). It is slated for deletion.

**Weight — one filled button per cluster:**

| Class                   | Meaning                                                              |
|-------------------------|----------------------------------------------------------------------|
| `btn-primary`           | The page's single main action. Create / Add / Save / Submit          |
| `btn-secondary`         | Affirmative action of a self-contained sub-form (e.g. filter Apply)  |
| `btn-outline-secondary` | Neutral, dismissive, repeated or secondary. The default              |
| `btn-success`           | Confirming or approving an item. **Not** "create"                    |
| `btn-warning`           | Reversible but consequential state change (reset status, clear data) |
| `btn-danger`            | Destructive and irreversible. Delete / Destroy                       |
| `btn-outline-light`     | Hero CTAs over a background image                                    |
| `btn-link`              | Inline controls with no button affordance                            |

Permission level is not a colour — admin-only actions use normal weights.

**Size:**

- `btn-sm` — dense containers: table rows, filter toolbars, card headers,
  `btn-group` pills, in-page toolbars.
- default — page-level actions, form submit clusters, modal footers.
- `btn-lg` — hero CTAs only.

**Removed — do not reintroduce:**
`btn-xs`, `btn-small`, `btn-mini`, `btn-default` (BS2/BS3 sizes and variants),
`btn-hollow`, `btn-load`, `btn-complete`, `btn-next` (2015 design comp),
`icon-*` / `icon-white` (BS2 glyphs — use `fa fa-*`), `bs3`, `btn-admin`,
`hide` (BS3 — use `d-none`).

**Retained custom classes:**

- `.btn-circle` — step-wizard indicator, always with `btn-outline-secondary`.
- `.btn-icon-svg` — sizing for inline SVG icons inside buttons.
- `.btn-file` — file-picker positioning hack, not a colour.

Field help icons are styled solely by `a.fieldHelp` in
`scss/modules/_components.scss`. Taglibs emit `class:'fieldHelp'` only — the class is also the JS tooltip binding hook
(`bvp-common.js`, `bindTooltips`).

#### Modals

All modals are Bootstrap 5 native. There is no modal library — bootbox was deleted on 2026-09-25.

Two ways to open one, and no third:

| Context                                       | Mechanism                                        |
|-----------------------------------------------|--------------------------------------------------|
| Content loaded from a fragment URL            | `bvp.showModal({url, title, size, buttons, …})`  |
| Inline markup already on the page             | `bvp.showModal({message, title, …})`             |
| Confirmation before a destructive action      | `bvp.confirm(message, onConfirm)`                |
| Confirmation before a reversible action       | `bvp.confirmSafe(message, onConfirm)`            |
| Message with a single dismiss button          | `bvp.alert(message)`                             |
| A modal that is part of the page's own markup | hand-written `.modal` + `data-bs-toggle="modal"` |

`bvp.confirm` and `bvp.alert` are thin wrappers over `showModal`. **`onConfirm` runs only when the user confirms** —
there is no boolean argument. The old `function(result) { if (result) … }` shape is gone; reintroducing it silently
breaks the action, because `result` would be `undefined`.

Anything needing custom button labels or a dismiss callback uses `showModal`'s `buttons` map directly
(`{ key: { label, className, callback } }`) rather than growing the `confirm`/`alert` signatures. A callback returning
`false` keeps the modal open. Button `className` follows the button conventions above — `btn-danger` for destructive
confirms, `btn-outline-secondary` for Cancel.

`size` takes `'small'`, `'large'` or `'extra-large'`, mapped to `modal-sm` / `modal-lg` / `modal-xl`. The helper builds
the markup, appends it to `<body>`, and **disposes and removes the element on `hidden.bs.modal`**, so modals do not
accumulate in the DOM. `bvp.hideModal()` closes only modals the helper opened; pages with their own modal markup manage
their own.

Titles are set with `textContent` and bodies with `innerHTML` — body HTML is trusted app content, titles are not
markup.

Any control still focused inside a closing modal is blurred on `hide.bs.modal`, and focus returns to the element
that opened it on `hidden.bs.modal`. This is required, not cosmetic: Bootstrap 5.0.2 sets `aria-hidden="true"` on
the modal root while a control inside it still has focus, which assistive technology blocks outright. The split
across the two events is deliberate — 5.0.2 tears down its `focusin` trap *inside* `hide()`, after `hide.bs.modal`
has been dispatched, so restoring focus any earlier is caught by the trap and bounced back onto the modal root.
Do not collapse the two handlers, or remove the focus restore, without first confirming the vendored Bootstrap has
been upgraded past this behaviour.

Native `window.confirm()` / `window.alert()` are not used anywhere in app code — they block the page, cannot be
styled, and on `<g:actionSubmit onclick="return confirm(…)">` they silently coupled a delete action to a browser
dialog. Where a confirmation must gate a native form submit, prevent the default, confirm, then re-trigger the
control so Grails still receives its `_action_*` parameter.

**Removed — do not reintroduce:** bootbox in any version; `bootbox.alert` / `.confirm` / `.dialog` / `.hideAll`;
`<asset:javascript src="bootbox">`; `//= require bootbox`; the `(message, cancelLabel, okLabel, callback)` confirm
signature (bootbox 6 threw `Invalid argument length` on it); a boolean-result confirm callback; `.modal()` jQuery
plugin calls; `window.confirm()` / `window.alert()`; `onclick="return confirm(…)"`.

#### Badges

Render Bootstrap badges with `<web:badge>` (or `web.badge` from another tag library), not handwritten badge markup.
The tag supplies `.badge rounded px-2 py-1`; `scss/modules/_badges.scss` owns the colour modifiers.
BS3's `.label` / `.label-*` is gone.

Use `badge="validated"`, `badge="answered"` or a label-category colour such as `badge="${labelColourName}"`.
The existing aliases `success`, `warning` and `primary` remain supported, as does `default="true"` for a neutral badge.
Use `class` for extra styling or Bootstrap colours; explicit padding classes override the defaults.
Badges always use `rounded`; custom rounding classes are removed by the tag.
HTML attributes such as `id`, `title`, `aria-*` and `data-*` are preserved and escaped. Body markup is preserved.
For a dropdown trigger use `element="button" type="button"`; existing block badges can use `element="div"`.
Without a badge type, `default="true"` or CSS classes, the tag renders only its body.

Two modifier vocabularies, because the app has two unrelated kinds of tag. **Never mix them.**

| Vocabulary | Modifiers | Use for |
|---|---|---|
| Status (semantic) | `--neutral`, `--archived`, `--inactive`, `--in-progress`, `--transcribed`, `--saved`, `--validated` | State the app decides |
| Palette (decorative) | `--base`, `--green`, `--red`, `--yellow`, `--blue`, `--lightblue`, `--orange`, `--purple`, `--darkgrey` | Label-category colour an admin picked |

The palette set mirrors the `LabelColour` enum (`src/main/groovy/au/org/ala/volunteer/LabelColour.groovy`) one-for-one,
so `LabelCategory.labelColour` maps straight to a class name and needs no lookup table. Default is `base`. Adding an
enum value means adding the matching modifier.

The tag standardises all badges to softened corners using `rounded`, not `rounded-pill`.
Modifiers set `background-color` only, except
`--yellow`, `--green`, `--inactive` and `--validated`, which also set `color: #212529` because their backgrounds fail
contrast against white.

Status colours are deliberately not derived from the palette ones — a category that happens to be green must not
start meaning "validated".

**Removed — do not reintroduce:** `.label` and every `.label-*` (BS3, and unstyled since BS4 — the app's tags had no
padding or radius for years); `badge-*` single-dash colour variants (BS5.0 removed them; use `bg-*` or our
modifiers); label or badge rules in `digivol-custom.css`; `ProjectController.LABEL_COLOURS` and the
`catColourMap` / `labelColourMap` model key it fed.

#### Alerts, dropdowns and progress bars

These three components are **pure Bootstrap**. There is no custom CSS for any of them and none should be added —
verified 2026-09-25, `grep '\.alert'` over the whole SCSS pipeline and `digivol-custom.css` returns nothing.

**Alerts** always carry a variant: `alert-success`, `alert-info`, `alert-warning` or `alert-danger`. A bare
`class="alert"` renders a transparent border and no background — effectively invisible. The one exception is a
placeholder whose variant is applied at runtime (`admin/tools.gsp` 146, where the S3 test result picks the variant
from the response); those still need `role="alert"`.

**Dismiss buttons** are `<button type="button" class="btn-close" data-bs-dismiss="alert|modal" aria-label="Close">`
with **no content**. BS5 draws the × as a background image, so a literal `&times;` inside renders a *second* ×.
Never `aria-hidden="true"` on a close button — it is focusable, and hiding it from assistive technology while
leaving it in the tab order is the same defect class as the modal `aria-hidden` issue.

**Dropdown toggles** get their caret from `.dropdown-toggle::after`. Do not add a caret glyph — no
`<span class="caret">` (BS3, no CSS since BS4) and no `fa-caret-down`.

**Progress bars** are `.progress > .progress-bar`, with `progress-bar-striped` / `progress-bar-animated` for the
striped and animated variants. BS2's `.progress-striped.active > .bar` is gone. The inner element carries
`role="progressbar"`, `aria-valuenow/min/max` and an `aria-label`; JS that updates the width must update
`aria-valuenow` too, or screen readers report a bar frozen at its initial value.

**Removed — do not reintroduce:** `alert-block` (BS2); a bare `class="alert"` with no variant; `&times;` inside
`.btn-close`; `aria-hidden` on a close button; `<a href="#">` (use a `<button>`);
`<span class="caret">`; `.progress-striped`, `.progress.active`, `.bar`; `<tr class="alert">` (use `table-warning`).

#### Tables:

Use Bootstrap 5's `.table` base class for standard data tables. Add modifiers such as `table-striped`, `table-hover`,
`table-bordered` or `table-sm` only when the table needs them; `table-sm` is the compact-spacing replacement for
Bootstrap 3's `table-condensed`. For narrow screens, wrap the table in `.table-responsive` rather than putting that
class on the table.

Keep email/presentation tables, transcribe layout tables and bespoke interactive result widgets outside this convention.
Keep component-specific table styling scoped to its component. Notebook task-history and badge-list table/card styling
belongs to `.task-history-table` and `.badge-list-table` in `notebook-2/_notebook.scss`; shared notebook globals must
not style bare `table`, `thead`, `tbody`, `th` or `td` elements.

**Removed — do not reintroduce:** `table-condensed`; bare table-element styling in shared notebook globals.

#### Typography:



Base size is set once in `scss/base/_variables.scss` (`$font-size-body`) and applied in `scss/modules/_typography.scss`.
`html { font-size: 100% }` keeps the app responsive to the user's browser font-size setting (WCAG 1.4.4), so all sizes
must be `rem` via the `$font-size-*` scale — never hard-coded `px`.

Exception: `font-size` used to size an icon glyph rather than text may stay in
`px`. Comment these so they aren't mistakenly tokenised.

Do not reference `$font-size-base` / `$font-size-small` / `$font-family-base` — those come from the BS3 leftover
`scss/bootstrap/_variables.scss`, which has no remaining typography consumers and is slated for deletion.

**Headings:**

`h1`–`h6` are sized once in `scss/modules/_typography.scss` from the
`$font-size-*` scale (h1 26px … h6 12px, against a 14px body). Do not set heading `font-size` per container — that is
what caused `h3` to render smaller than `h2` inside `.a-feature`.

Display/hero headings opt in explicitly: `.a-feature.home h1` and
`.a-feature.wildlifespotter h1` use `$font-size-3xl`. Everything else uses the global scale.

`.eyebrow`, `.eyebrow--body` and `.modal h5` (via the `eyebrow` mixin) are eyebrow styles — uppercase,
letter-spaced section labels, not heading sizes. Their typography is intentional; do not change it as part of heading
scale adjustments.

`font-size` used to size an icon glyph rather than text may stay in `px`:
`.icon-size` (87px) and `.digivol-logo` (0.5rem) are the only such exceptions.

#### Forms:

All form styling lives in `scss/modules/_forms.scss`, imported from `main.scss`
after `modules/components`. `digivol-custom.css` no longer contains any form rules — do not add them back there, it
loads after the SCSS and silently wins.

| Class                                                  | Meaning                                                            |
|--------------------------------------------------------|--------------------------------------------------------------------|
| `form-label fw-semibold`                               | Every label. Always paired with `for` + control `id`               |
| `form-control`                                         | Text-like `<input>` and `<textarea>` only                          |
| `form-select`                                          | `<select>`                                                         |
| `form-check` + `form-check-input` + `form-check-label` | Checkbox / radio                                                   |
| `form-check form-switch form-switch-lg`                | Boolean settings toggles                                           |
| `form-group`                                           | Local component (BS5 removed it): one label + control + help/error |
| `form-condensed`                                       | Wrapper for dense forms (transcribe widgets)                       |
| `form-text`                                            | Help text, referenced by `aria-describedby`                        |
| `is-invalid` + `invalid-feedback`                      | Field-level validation                                             |

Never set a fixed `height` on `.form-control` — it sizes from `padding` +
`line-height`. A fixed 25px height was the root cause of seven separate compensating patches across four files.

`.form-condensed` is the only sanctioned way to tighten form density. Do not override `.form-control` in a page
`<style>` block or inline `style=`.

Where a label sits in its own `col-*`, use a standalone `.form-check-input`
without the `.form-check` wrapper — the wrapper's `padding-left` is for an adjacent label.

There is one `.form-control` size. `.form-control-sm` / `.form-control-lg` are inert: `_forms.scss` sets an
unqualified `padding: 5px 8px` that beats Bootstrap's modifier padding at equal specificity. Do not use them, and do
not scope the override to re-enable them. Use `.form-condensed` if a form needs to be tighter.

`.form-select` is sized to match `.form-control` in `modules/_forms.scss` (immediately after it, so the two stay
adjacent). Three declarations, all load-bearing: `padding: 5px 28px 5px 8px` (the 28px right gutter is 8px + the
16px arrow + a 4px gap); `-moz-padding-start`, which Bootstrap sets to `calc(0.75rem - 3px)` and which is *more
specific than `padding` in Firefox only*, so without overriding it Firefox alone keeps 12px of left padding; and
`background-position: right 8px center`, because Bootstrap pins the arrow at `right 0.75rem` and it would otherwise
sit inside the new gutter and clip the text. Changing `.form-control`'s padding means changing all three.

Selects enhanced by Tom Select (`bvpSelect.init`) carry **no class** — the widget hides the original `<select>` and
renders its own markup, so `form-select` would style an invisible element. The four sites are `#recipient`
(`institutionMessage/_form.gsp`), `#byproj` (`admin/manageUserRoles.gsp`), `#tag-select` (`user/edit.gsp`) and
`#tag` (`landingPageAdmin/editSelections.gsp`).

The app has no `<select multiple>` or `[size]` anywhere. If one is added, note Bootstrap's `.form-select[multiple]`
resets `padding-right` and drops the arrow, and is more specific than our override — so the override above would not
reach it.

Focus rings are themed on `$focus-ring-color` (= `$link-color`) so form controls match `a:focus-visible` in
`base/_base.scss`. Never `outline: none`
or `outline: 0` on a focusable control (WCAG 2.4.7).

#### Required fields

One mechanism: **`.form-group.required`**, which renders the asterisk via
`.form-group.required .form-label:after { content: "*" }` (`modules/_forms.scss` 74-76). It is the only required
marking with any CSS behind it, and the only one permitted.

**The asterisk is decoration; the attribute carries the meaning.** CSS `::after` content is not reliably exposed to
assistive technology, so every `.form-group.required` must contain a control carrying `required` — or
`aria-required="true"` where native `required` is unsuitable. Two cases where it is unsuitable, both real here:

- **TinyMCE-backed textareas** (`class="mce"`). TinyMCE hides the real `<textarea>`, and the browser refuses to
  submit a form containing an invalid control it cannot focus, so native `required` makes the form permanently
  unsubmittable. Use `aria-required="true"` and let the server enforce it (`newsItem/create.gsp`, `edit.gsp`).
- **Conditionally-shown fields.** Same problem — a `required` control inside a `d-none` group blocks submit with a
  non-focusable validation target.

**Do not mark a boolean checkbox required.** `nullable: false` on a Boolean is satisfied by `false`, so the field
is never actually mandatory, and native `required` on a checkbox means "must be ticked" — a different and wrong
constraint. The asterisks on `NewsItem.isActive` and `LandingPage.enabled` were removed on this basis.

A field marked required must genuinely be required — check the domain constraints, not the existing markup. Several
asterisks in the app were decorative fiction before this was standardised.

**Removed — do not reintroduce:** `.required-indicator` (a span containing a literal `*`; it never had any CSS and
rendered only as text, so it double-printed wherever `.form-group.required` was also present); asterisks hard-coded
into label text or into a `<g:message default="…">`; `font-weight` as a required signal.

#### Field-level validation

Validation feedback is **server-side only**. Grails controllers re-render the form with errors on the bean; there is
no client-side constraint validation to hook. The `validate[required]` class `TranscribeTagLib` 215 emits targets
jQuery validationEngine, which **is not in this codebase** — it is inert markup. The only client-side validator is
the home-grown `transcribeValidation` module, which is a separate mechanism on transcribe pages and keys off the
`validationRule` attribute, not off these classes.

The pattern, per field:

```gsp
<div class="form-group">
    <label class="form-label fw-semibold col-md-3" for="name">…</label>
    <div class="col-md-6">
        <g:textField name="name" class="form-control ${hasErrors(bean: bean, field: 'name', 'is-invalid')}" …/>
        <cl:fieldError bean="${bean}" field="name"/>
    </div>
</div>
```

**`is-invalid` goes on the control, not the wrapper.** This is the one thing that makes the migration from BS3 more
than a rename: BS3's `has-error` was a `.form-group` class, whereas Bootstrap 5 styles `.form-control.is-invalid` /
`.form-select.is-invalid` / `.form-check-input.is-invalid` and reveals the message with
`.is-invalid ~ .invalid-feedback` (`bootstrap.css` 2842) — a **general sibling** selector. The feedback block must
therefore follow the control *in the same parent*. In an `.input-group`, put it inside the group as the last child;
Bootstrap explicitly excludes it from the border-radius selectors (`bootstrap.css` 2723).

`<cl:fieldError>` (`VolunteerTagLib`) renders the `invalid-feedback` div, or nothing when the field has no errors.
It escapes messages explicitly with `HtmlUtils.htmlEscape` rather than `encodeAsHTML()`, because
`grails.views.gsp.codecs.taglib` is `none` (`application.yml` 67) so nothing encodes taglib output for us — and a
Grails validation message interpolates the **rejected value**, which is user input.

No custom CSS is needed or wanted: Bootstrap's invalid-state rules out-specify our sizing overrides
(`.form-select.is-invalid:not([multiple]):not([size])` is (0,4,0) and `.form-control.is-invalid` is (0,2,0), against
(0,1,0) for our unqualified `.form-control` / `.form-select`), so Bootstrap's error-icon padding and the select's
two-icon layout apply correctly in the invalid state while our padding applies in the normal state. Do not add
`.is-invalid` or `.invalid-feedback` rules to the SCSS.

**Removed — do not reintroduce:**
`form-horizontal`, `control-group`, `controls`, `control-label`, `input-xlarge`/`-large`/`-medium`/`-small`, `uneditable-input` (BS2);
`has-error`, `help-block` (BS3 — use `is-invalid` / `invalid-feedback` / `form-text`); `hasErrors(…, 'errors')` and
`hasErrors(…, 'error')` (same dead-class shape, neither has any CSS); `is-invalid` on a `.form-group` wrapper
(it belongs on the control); `form-control` on a checkbox or radio;
`form-control` on a `<select>` (use `form-select`); fixed
`height` on `.form-control`; inline `style="height:…"` on a select; `select[type="text"]` (matches nothing), `form-control-sm`, `form-control-lg`.

Note: `form-control` **is** correct on `<input type="file">` — Bootstrap 5 styles it. See "File uploads" below. An
earlier version of this list banned it, which was a BS3 carry-over.

#### Search fields

Owned by `scss/modules/_search.scss` (moved out of `layouts/_nav.scss` — the component is body content, not navigation).

| Context | Markup |
|---|---|
| Navbar and volunteer-facing page search | `.custom-search-input[.body]` > `<form role="search">` > `.input-group` > `input[type=search].form-control` + `<button class="btn" type="submit">` |
| Admin search in a card/filter toolbar | plain `.input-group` > `.form-control` + `<button class="btn btn-sm btn-primary" type="button">` |
| Admin filter field with an explicit Apply button | bare `.form-control`, no `input-group`, no icon button |
| Search inside a modal or tool panel | `.custom-search-input.in-modal` |

Every search control needs a `visually-hidden` `<label for>`; a placeholder is not a label. Icon-only buttons need
`aria-hidden="true"` on the `<i>` and a
`visually-hidden` text label.

**The label must sit outside `.input-group`.** Bootstrap 5 derives input-group border radii and the -1px overlap margin
from `:first-child` / `:last-child`
(`bootstrap.css` 2713–2727). Any extra element inside the group — even a zero-layout `visually-hidden` label — shifts
those selectors and squares off the control. Never put anything in an `.input-group` except the controls themselves.

Typeahead inserts a `.twitter-typeahead` wrapper at runtime. `_forms.scss` lets that wrapper flex as the control
and passes Bootstrap's input-group corner radii down to the input and hint.

The pill's focus ring is drawn on the wrapper via `:focus-within`; the inner input suppresses its own `box-shadow`. This
is the one sanctioned place where a
`.form-control` focus shadow is removed, because the wrapper draws it instead.

`.custom-search-input` is a poor name (it is neither custom nor nav). Renaming touches 11 GSPs for no user-visible
gain — do it when the 2015 static design is deleted.

**Removed — do not reintroduce:** `height` on `.custom-search-input input`;
`border-radius … !important` on the wrapper; `class="btn"` with no variant; icon-only search buttons with no accessible
name; `.custom-search-input` on admin pages.

The pill clips its children (`overflow: hidden`) so square corners can't poke through the 10px radius. Children must not
re-round their corners to match, and nothing inside the pill may overflow it — if a typeahead or suggestion list is ever
added, it will need to be positioned outside the wrapper.

#### Pagination

All pagination markup is emitted by `PaginationTagLib` (`<cl:paginate>`). Call sites pass data, not classes. Never
hand-write `.pagination`, `.page-item` or
`.page-link` in a GSP, and never wrap the tag in a positioning `<div>` — the
`<ul>` centres itself.

| Class                       | Meaning                                                     |
|-----------------------------|-------------------------------------------------------------|
| `.pagination`               | The `<ul>`. Emitted by the taglib. Centred by default       |
| `.pagination-end`           | Right-aligns the paginator. notebook-2 pages only (5 sites) |
| `.page-item` / `.page-link` | Emitted by the taglib                                       |

Owned by `scss/modules/_pagination.scss`, imported from `main.scss` after
`modules/forms`. Bootstrap 5's own `.pagination` rules supply the box model; our file only themes colour, alignment and
focus.

The active-step colour is per-institution. `layouts/_commonCss.gsp` sets
`--brand-primary` on `:root` from `page.primaryColour`; the SCSS reads
`var(--brand-primary, #{$brand-color})`. Do not reintroduce a `.pagination`
selector into that inline `<style>` block — add the custom property instead. That block loads last and silently wins
over the SCSS.

`prev=""` / `next=""` suppresses an arrow entirely. The taglib tests
`attrs.prev != null`, not truthiness, because `""` is falsy in Groovy.

Arrow text comes from `default.paginate.prev` / `default.paginate.next` in
`messages.properties` (16 locales). The `&laquo;` / `&raquo;` literals in the taglib are the fallback for a missing key,
not the default.

**Removed — do not reintroduce:** `.pagination` on a wrapper `<div>`; nested
`div.pagination > ul.pagination`; BS3 child selectors (`.pagination > li > a`,
`.pagination > .active > span`); `.pagination-list`, `.pagination-list__item`,
`.pagination-list__item--highlight`; `$pagination-*` and `$pager-*` in
`scss/bootstrap/_variables.scss`; `float: right` on a paginator;
`class="step"` on page links; pagination rules in `digivol-custom.css` or a page
`<style>` block.

#### Date pickers

Four libraries render dates. Do not add a fifth, and do not migrate between them without a reason beyond consistency —
each is load-bearing where it sits.

| Context                             | Mechanism                                                   |
|-------------------------------------|-------------------------------------------------------------|
| GSP form needing a date             | bootstrap-datepicker 1.9.0 on `input[type=text].datepicker` |
| Angular 1 pages (`stats/index.gsp`) | `uib-datepicker-popup`. Legacy, maintenance only            |
| SlickGrid spreadsheet cells         | jQuery UI `datepicker` (`slickgrid.js` `DateEditor`)        |
| Transcribe partial-date ranges      | `_dateWidget.gsp` — six text inputs, not a calendar         |

bootstrap-datepicker is **vendored** at
`assets/lib/compile/bootstrap-datepicker/1.9.0/`, exposed through the
`bootstrap-datepicker` JS and CSS asset manifests. Never load a picker from a CDN.

Single-date markup is `.input-group` > `input.form-control.datepicker` +
`button.btn.btn-outline-secondary.datepicker-trigger` carrying `fa-calendar`,
`aria-hidden="true"` on the `<i>` and a `visually-hidden` label. The visible
`<label for>` sits **outside** the input group, per the search-field rule. Range pickers (`input-daterange`) bind to the
container and open on focus — they need no trigger button.

Trigger handlers must be scoped to `.datepicker-trigger`. A handler bound to
`.input-group-text` captures every input group on the page.

Styling is owned solely by `scss/modules/_datepicker.scss`, imported from
`main.scss` between `modules/components` and `modules/forms`. The selected day reads
`var(--brand-primary, #{$brand-color})`, as pagination does. The vendor stylesheet's own selectors are short and
unprefixed (`.active`, `.today`,
`.prev`, `.next`, `.day`) — **always nest them inside `.datepicker`**. Unscoped,
`.active` collides with nav items and `.page-item.active`.

**Removed — do not reintroduce:** CDN `<link>`/`<script>` for a picker;
`.datepicker` or bare `.active`/`.today`/`.prev`/`.next` rules in a page
`<style>` or in `digivol-custom.css`; `<span class="input-group-text">` as an interactive trigger; unscoped
`$('.input-group-text')` handlers; `fa-th-large`
as a calendar glyph; `templates: { leftArrow / rightArrow }` restating library defaults; `.grails-date`; `form-inline`.

#### File uploads

Bootstrap 5 styles file inputs natively. `<input type="file" class="form-control">` renders a real browse button via
`::file-selector-button` — focusable, localised by the browser, no JavaScript. That is the only sanctioned markup.

| Context                  | Markup                                                                          |
|--------------------------|---------------------------------------------------------------------------------|
| Any file upload          | `<label class="form-label fw-semibold" for="x">` then `<input type="file" id="x" name="x" class="form-control">` |
| Upload with its own button | `.input-group` > the input + the submit button                                |
| Angular template-config pages | `ngf-select` on `<button type="button">`. Legacy, maintenance only         |

The button label is the browser's ("Choose File", "Browse…"), not the app's. This is deliberate — it is the control the
user already knows, and it is correct in every locale without translation.

Theming lives in `scss/modules/_forms.scss` alongside the rest of the form styling. **The negative margin on
`::file-selector-button` must mirror `.form-control`'s padding.** Bootstrap bleeds the button to the edge of the
control with `margin: -0.375rem -0.75rem`, the negative of *its* padding; we override that padding to `5px 8px`, so
the margin has to follow or the button overhangs the border. Only the standard
`::file-selector-button` selector is needed — Blink and WebKit alias `::-webkit-file-upload-button` to it, and our
file loads after `bootstrap.css`.

`form-control-sm` is not used on uploads: the app has one form-control size (see Forms conventions).

**Removed — do not reintroduce:** the `bootstrap.file-input` plugin and
`bootstrapFileInput()`; `.btn-file`, `.file-input-wrapper`, `.file-input-name`;
`data-filename-placement`; `opacity: 0` file inputs; `outline: none` on a file input; a wrapper `<a>` or `<div>` used
as a fake browse button; `btn-default` on an upload wrapper; `border-radius … !important` scoped to an upload wrapper;
`type="file"` on a `<button>`.

