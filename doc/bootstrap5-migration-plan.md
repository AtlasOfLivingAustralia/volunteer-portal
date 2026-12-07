# Bootstrap 5.0.2 Migration Plan (Targeted)

## Goal

Migrate from Bootstrap 3.3.7 to Bootstrap 5.0.2 in safe, reviewable steps with minimal regressions.

## Scope Snapshot (from audit)

- BS3 class hits: **1309**
- BS3 data API hits (`data-toggle`, etc.): **55**
- BS3 JS plugin API hits (`.modal()`, etc.): **8**
- Largest hotspot: `grails-app/views/transcribe/templateViews/**`
- Global-risk files: `grails-app/views/layouts/**`, `grails-app/assets/scss/bootstrap/**`

---

## Phase 1 — Asset + Layout Foundation

**Objective:** Load BS5 correctly and prevent global breakage before page-level migrations.

### Tasks

- [X] Replace Bootstrap 3 assets in `grails-app/assets/lib/compile/bootstrap*` with Bootstrap 5.0.2 assets.
- [X] Ensure Popper is included (Bootstrap bundle JS or separate Popper).
- [X] Update style/script includes in:
    - [X] `grails-app/views/layouts/digivol-main.gsp`
    - [X] `grails-app/views/layouts/digivol-task.gsp`
    - [X] `grails-app/views/layouts/digivol-projectSettings.gsp`
    - [X] `grails-app/views/layouts/_condensedNav.gsp`
- [X] Keep jQuery only for legacy app scripts; do not rely on it for Bootstrap components.
- [X] Add temporary bridge stylesheet (small, utility-only).

### Done when

- [X] No Bootstrap 3 JS include remains in layout files.
- [X] App shell renders without fatal JS errors.
- [X] Navbar collapse works on mobile in main layouts.

---

## Phase 2 — Global Markup API Migration

**Objective:** Migrate shared Bootstrap attributes/classes used across layouts and common partials.

### Tasks

- [X] Convert data attrs in layouts/common:
    - [X] `data-toggle` -> `data-bs-toggle`
    - [X] `data-target` -> `data-bs-target`
    - [X] `data-dismiss` -> `data-bs-dismiss`
- [X] Update close button markup in alerts/modals.
- [X] Replace utility classes where encountered:
    - [X] `pull-left/right` -> `float-start/end`
    - [X] `text-left/right` -> `text-start/end`
    - [X] `img-responsive` -> `img-fluid`

### Done when

- [X] No `data-toggle|data-target|data-dismiss` remain in `grails-app/views/layouts/**`.
- [X] Core navigation and global dismissible UI function in BS5.

---

## Phase 3 — High-Impact Page Migrations

**Objective:** Migrate the highest-hit individual pages before bulk folders.

### Priority files

- [X] `grails-app/views/stats/index.gsp`
- [X] `grails-app/views/frontPage/edit.gsp`
- [X] `grails-app/views/template/edit.gsp`

### Common replacements

- [X] `panel*` -> `card*`
- [X] `btn-default` -> `btn-secondary`
- [X] form labels/help classes to BS5 equivalents
- [X] old grid/offset utility cleanup

### Done when

- [X] Each page renders and key interactions work.
- [X] No BS3-only component classes remain on migrated pages.

---

## Phase 4 — Transcribe Domain Migration (Largest Block)

**Objective:** Complete the biggest hotspot end-to-end.

### Targets

- [X] `grails-app/views/transcribe/templateViews/**`
- [X] `grails-app/views/transcribe/task.gsp`
- [X] `grails-app/views/transcribe/_imageSelectWidget.gsp`
- [X] `grails-app/assets/javascripts/transcribe/**`

### Tasks

- [X] Migrate tabs/collapse/dropdown/modal markup + data attrs.
- [X] Replace BS3 jQuery plugin calls with BS5 JS API where needed.
- [ ] Validate task flows (open, save, navigate, modal actions).

### Done when

- [ ] No BS3 data attrs remain in transcribe views.
- [ ] No `.modal()/.tab()/.collapse()/.dropdown()` BS3 usage remains in transcribe JS.
- [ ] Primary transcribe workflow passes manual smoke test.

---

## Phase 5 — Remaining Data-API Hotspots

**Objective:** Finish pages still using old Bootstrap data APIs.

### Targets

- [X] `grails-app/views/user/notebook.gsp`
- [X] `grails-app/views/picklist/manage.gsp`
- [X] `grails-app/views/institutionAdmin/index.gsp`
- [X] `grails-app/views/institutionAdmin/applications.gsp`
- [X] `grails-app/views/task/manageUploads.gsp`
- [X] `grails-app/views/admin/manageUserRoles.gsp`
- [X] Other files reported by grep

### Done when

- [X] No remaining old Bootstrap data attrs in views/taglibs.

---

## Phase 6 — Cleanup + Bridge Removal

**Objective:** Remove temporary compatibility code and finalize.

### Tasks

- [X] Remove temporary bridge CSS.
- [X] Remove dead BS3 overrides from:
    - [X] `grails-app/assets/scss/bootstrap/**`
    - [X] `grails-app/assets/scss/modules/**`
    - [X] `grails-app/assets/stylesheets/*.css`
- [X] Final grep sweep and fix residuals.

### Done when

- [X] No BS3 class/API patterns remain.
- [X] UI regression checklist complete.

---

## Regression Checklist (Run each phase)

- [X] Main nav collapse/expand on mobile
- [X] Modals open/close/backdrop behavior
- [X] Tabs switch correctly
- [X] Dropdowns and collapse toggles work
- [X] Key create/edit forms still submit and validate
- [X] Top user workflow per affected area works

---

## Phase 7

**Objective:** Migrate defunct bootstrap plugins

### Tasks

- [X] Bootstrap Notify
- [X] Bootstrap colorpicker
- [X] Bootstrap datepicker
- [X] Bootstrap fileinput
- [X] Bootstrap select
- [X] Bootstrap switch
- [X] jQuery UI
- [X] qTip

---

## Phase 8

**Objective:** Fix UI styles

### Prompt for AI assistance

#### Task

Standardise <AREA> across the app as part of Phase 8 of doc/bootstrap5-migration-plan.md.

#### Context you must load first

- doc/bootstrap5-migration-plan.md — especially the "Button conventions (established Phase 8)" section and the Tracking
  Log.
- .github/copilot-instructions.md — style guardrails. Follow the conventions already established there. If this task
  needs a new convention, propose it before writing code.

#### Step 1 — Audit (read-only, no edits)

Grep the codebase and report, before changing anything:

- every file/line touching <AREA>, grouped by pattern
- which SCSS file currently owns each rule, and load order
- dead / BS2 / BS3 / 2015-design-comp leftovers
- anything that is a bug rather than a style inconsistency
- anything out of scope that you noticed (a11y, semantics, duplication)
  Give me counts, not just examples, so I can judge the size.

#### Step 2 — Propose

Based on the audit, propose:

- the convention table (what class means what, when to use which)
- a numbered, independently reviewable step list, ordered so that each step leaves the app working
- explicit "removed — do not reintroduce" list
- anything you recommend deferring, and why Stop. Wait for my sign-off before editing.

#### Step 3 — Implement

Work one numbered step at a time. After each step:

- list files changed and why
- flag anything you found mid-step that changes the plan Don't batch unrelated fixes into a step. Don't add abstraction,
  configurability or error handling I didn't ask for.
- Allow me to commit changes in logical chunks. Pause implementation after each step to allow me to commit if I want. Wait for my sign-off before moving to the next step.

#### Step 4 — Document

When the task is done, update doc/bootstrap5-migration-plan.md:

- tick the task checkbox
- add/extend the conventions section (single source of truth, no duplication of what's already documented). Only update if updates were required to adhere to the widely-accepted conventions; don't add a new convention just because you think it would be nice.
- Generate a dated Tracking Log entry summarising the work done. Do not be too verbose; be concise and to the point. 
- add new unchecked follow-up items for everything found but deliberately not done, each with enough detail (file +
  line + symptom) to action cold
- for follow-ups needing a judgement call, include a "Prompt:" line stating the decision to be made
- Generate a concise commit message for the changes, suitable for a single commit. Include the task number and a short description of what was done.
- Try not to be too wordy. Be concise and to the point. No fluff.

#### Constraints

- Report findings, don't silently fix out-of-scope things — add them as follow-ups instead.
- Call out speculative generality in anything you or I propose.
- If a grep looks truncated, say so and re-run narrower; don't assume.

### Tasks

Work the groups in the order below. The order is a dependency/efficiency sequence, not a priority cut — everything here
ships before release. Shared conventions land before the pages that consume them, legacy markup is deleted before
anything restyles it, and the CSS ownership moves happen last so no task is rebased mid-flight.

Behaviour bugs found while styling live in **Phase 8a**, not here.

#### Completed

- [X] Standardise button styles
- [X] Standardise font sizes & breadcrumbs
- [X] Standardise form styles (inc bvp checkboxes)
- [X] Standardise search form styles
  - [X] Volunteer facing search form should mirror navbar search field
  - [X] Admin search form field should mirror task/list
- [X] Fix pagination styles
- [X] Fix date picker styles
- [X] Fix file upload browse button style
- [X] Help text icons
- [X] `.form-control { padding: 5px 8px }` (`modules/_forms.scss` 27) silently disables `.form-control-sm` and
  `.form-control-lg`. Bootstrap sets their padding in `bootstrap.css`, which loads first, so our unqualified
  `.form-control` rule wins at equal specificity and both size modifiers become inert (font-size and border-radius
  still apply). Found during the file-upload task, which is why no upload uses `form-control-sm`.
- [X] `project/index.gsp` 105 — `<a disabled="disabled">` is invalid; `disabled`
  is not an anchor attribute. Needs `class="disabled"` + `aria-disabled="true"`
    + `tabindex="-1"`. (Fold into the a11y item.)
- [X] `project/index.gsp` 76/82/94 — tutorial panel `<h4>` headings dropped from 24px to 16px with the new scale.
  Confirm they still read as headings; if not, adjust `font-weight` rather than reintroducing a size override.
- [X] `newsItem/create.gsp` 24 loads bootstrap-datepicker CSS from a public CDN — external runtime dependency and
  supply-chain exposure on an admin page. Vendor it with the other assets.
- [X] `TranscribeTagLib.getWidgetHtml` has 15 widget branches and no tests. It is private and depends on `Task`,
  `TemplateField`, `field.template.viewParams`
  and GORM statics (`ValidationRule`, `Picklist`), so a unit test currently costs more than it's worth.
    - Prompt: "Decide whether to separate widget rendering from GORM lookups to make it testable, or accept it as
      untested legacy."
- [X] `.btn-file input[type=file]` (`digivol-custom.css` 30–44) is `opacity: 0`
  **and** `outline: none`, and the visible `.btn-file` has no `:focus-within`
  style — the file picker gives keyboard users no focus indicator.
    - Resolved 2026-09-23 by deleting `.btn-file` and the JS wrapper entirely rather than adding a ring. The native
      `input[type=file].form-control` is a real focusable control and takes the standard `.form-control:focus` ring.
- [X] **Confirm the pagination arrows should now read "Previous"/"Next".**
  Fixing the `default.paginate.*` lookup means English users now see words where they saw `«` / `»` for 15 years. The
  alternative is to change the *properties*
  to `&laquo;` / `&raquo;` in all 16 locale files and keep the glyphs. The arrows now carry `aria-label`, so the
  accessible name no longer depends on the visible text either way.
    - Prompt: "Decide glyphs or words for the pagination arrows. If glyphs, change
      `default.paginate.prev`/`.next` in all 16 `messages*.properties` rather than reverting the taglib lookup."

---

#### 1. Legacy sweep (BS2 + 2015 design)

*First: deleting dead markup and stylesheets shrinks the surface every later audit has to grep.*

- [X] Remove 2015 static design and dead css classes
    - Includes `static-design/20151006/css/bootstrap.css` — precompiled Bootstrap
      3.3.5 carrying the only `.pagination` and `.pager` component CSS left in the
      repo. Not referenced by the app; unrelated to `scss/bootstrap/_variables.scss`.
- [X] BS2 grid classes still live (`row-fluid`, `span1`–`span12`) — locality/ collectionEvent searchFragment, picklist
  images/wildcount/edit, user/notebookMainFragment, layouts/transcribeTool. Layouts currently collapse to full-width
  stacked divs.
- [X] BS2 form scaffolding (`form-horizontal`, `control-group`, `controls`)
  throughout fragments.
- [X] Sweep remaining `hide` → `d-none` outside the project filter blocks.
- [X] Dead BS2/BS3 classes found during the form sweep: `.well`
  (`user/edit.gsp` 108) and `.form` (`template/create.gsp` 30). Neither has any CSS. Fold into the BS2 grid/scaffolding
  sweep.

#### 2. Component standardisation

*Establishes the conventions groups 3–5 consume. Both blocking decisions were taken on 2026-09-25 — see the Tracking
Log entry for that date.*

- [X] Standardise modal styles — **decided: BS5 native, Bootbox retires.** Replaced bootbox 6.0.4 with `bvp.showModal`
  over `bootstrap.Modal`, plus `bvp.confirm` / `bvp.alert`. Completed 2026-09-25.
- [X] Fix aria-hidden warnings — **not** resolved by deleting Bootbox, as first recorded. Bootstrap 5.0.2 sets
  `aria-hidden="true"` on the modal root while focus is still on a control inside it. Fixed 2026-09-25 in
  `bvp-common.js` by returning focus to the opening element on `hide.bs.modal`.
- [X] Verify the aria-hidden fix covers the 8 hand-written `.modal` blocks in GSPs. The `bvp-common.js` fix only
  applies to modals the helper opens; page-owned modals dismissed via `data-bs-dismiss` hit the same Bootstrap 5.0.2
  behaviour. Known sites: `picklist/manage.gsp` 100, `task/manageUploads.gsp` 155, `label/editCategory.gsp` 203 and
  220, `template/manageFields.gsp` 95, `institutionAdmin/index.gsp` 146, `institutionAdmin/applications.gsp` 105,
  `layouts/digivol-task.gsp` 286.
- [X] Standardise alert styles — completed 2026-09-25. No custom alert CSS exists or should be added; alerts are
  pure Bootstrap. Retired `alert-block` and gave every variantless alert a variant.
- [X] `bvp.confirm` renders its OK button `btn-danger` because the overwhelming majority of confirmations are
  deletes, archives or permanent removals. **Decided 2026-09-26: non-destructive confirmations get a neutral OK,
  via a separate `bvp.confirmSafe` entry point (`btn-primary`) rather than an options object.** Both share a private
  `confirmWith` helper, so the colour is derived from which function the caller chose. Converted:
  `transcribe/cameratrap.js` 75 (recording an answer) and `admin/tools.gsp` 186 (both `.confirmation-required`
  buttons are index rebuilds). `template/edit.gsp` 319 was listed in error — it deletes a template and stays
  `bvp.confirm`.
  - Added task in Phase 9 to convert manual modal calls to `bvp.openModal`.
- [X] Tag styles are broken (label, label- *, pill, pill-*, badge, badge-*) — **decided: `.badge` with semantic
  modifiers.** Completed for the BS3 `label`/`label-*` half on 2026-09-25. The notebook-2 `.pill--*` half is
  deferred — see the follow-up below.
- [X] Migrate the notebook-2 `.pill--*` status tags to `.badge--*`. Deferred on 2026-09-25 because the pill modifiers
  are **shared between two roles**: the same `.pill--bg-question` / `--answered` / `--discussion` / `--announcement`
  classes render both a forum topic-type *tag* (`forum/index.gsp` 161/164, `forum/expeditions.gsp` 72/75,
  `forum/viewForumTopic.gsp` 27/29, `forum/editMessage.gsp` 28/30) and the *selected state of a filter control*
  (`forum/index.gsp` 51–63, `user/show.gsp` 126–130, plus the `addForumTopic.gsp` 101–118 JS that swaps
  `--selected` / `--unselected` variants). Filter-nav controls are out of scope by decision, so migrating only the
  tag half would leave the colour values defined twice. `user/show.gsp` 190 (`pill--bg-${row.status}`) is a genuine
  status badge and would convert cleanly.
- [X] `user/achievements.gsp` 69/72 uses `<button class="pill pill--bg-green">Achieved</button>` — a badge component
  rendered as a `<button>` for something that is not clickable. Same defect shape as the `.pill--bg-new-post`
  item in group 7. Found during the badge migration 2026-09-25.
- [X] Dropdown menu styles — BS3 `<span class="caret">` removed from all 11 dropdown toggles on 2026-09-25. **The
  "double caret" was not reproduced** — see the follow-up below.
- [X] Locate the reported double caret on dropdowns. Ruled out on 2026-09-25: `.caret` (no CSS anywhere in the
  pipeline, so the 11 spans rendered nothing — they were invisible dead markup, not a second arrow); custom
  `.dropdown-toggle` rules (none exist in our SCSS or `digivol-custom.css`); a Tom Select widget layered on a
  `.form-select` (the four `bvpSelect.init` targets are bare `<g:select>` with no `form-select` class);
  `notebook-2/_global.scss` `.nav-dropdown` (border and padding only, no arrow). A duplicate-glyph bug *was* found
  and fixed in the same sweep — `.btn-close` carrying a literal `&times;` — which may be what was actually seen.
- [X] `.progress > .bar` (BS2) in `picklist/wildcount.gsp` — fixed 2026-09-25.
- [X] `.progress > .bar` (BS2) — **two** sites, not one: `picklist/wildcount.gsp` (handlers at 128/133) and
  `achievementDescription/_form.gsp` 89–93 (handler at 223, which also had a bare `bar` element selector that never
  matched). Both converted to `.progress > .progress-bar` with `role="progressbar"` and live `aria-valuenow`.
  **Done 2026-09-25.**

#### 3. Forms completion

*Finishes the form conventions established 2026-09-22; everything here was explicitly deferred from that task.*

- [X] `form-control` on `<select>` should be `form-select`. **67 sites**, not "~40+" — completed 2026-09-28. The
  `frontPage/edit.gsp` 230–232 half of this item was resolved earlier: that block was dead (the page has no date
  field) and was deleted on 2026-09-23.
- [X] `task/list.gsp` 60 — `style="height:32px"` on `<select class="form-control statusFilter">`. The last survivor of
  the `height: 25px` era. Removed 2026-09-28 with the `form-select` sweep. (Actual line 62; the select starts at 61.)
- [X] Field-level validation feedback is absent. **Completed 2026-09-28** — 65 fields across 10 views migrated to
  `is-invalid` on the control plus a `<cl:fieldError>` block. Decided: messages come from the **server-side Grails
  bean-errors path only**; there is no client-side constraint validation to hook (see the Forms conventions).
- [X] Bare checkboxes that took `is-invalid` on 2026-09-28 but have no `form-check-input`, so BS5 draws no red
  state on them (the `<cl:fieldError>` message still renders, because `.is-invalid ~ .invalid-feedback` is
  class-agnostic): `template/edit.gsp` supportMultipleTranscriptions / isGlobal / isHidden,
  `landingPageAdmin/_generalForm.gsp` enabled, and `templateField/edit.gsp` mandatory / multiValue — the last two
  also sit in a `col-md-6 form-control-static`, which is a BS3 class with no CSS since BS4. **Completed 2026-09-28**
  by adding `form-check-input` to all six checkboxes, removing `form-control-static` from the two
  `templateField/edit.gsp` wrappers, and dropping the checkbox-row `&nbsp;&nbsp;` separators in `template/edit.gsp`.
- [X] Required-field marking is inconsistent. **Completed 2026-09-28.** Standardised on `.form-group.required`,
  which was already the only mechanism with any CSS behind it. 26 required fields now marked one way; the 5
  `required-indicator` spans and 17 hard-coded label asterisks are gone, and every asterisk is backed by a
  `required` or `aria-required` attribute so it is announced, not just drawn.
- [X] The HTML `required` attribute is written four ways across 34 sites: `required=""` (9), `required="required"`
  (14), `required="true"` (4) and bare `required` (6). **Completed 2026-09-29** by standardising all 34 to
  `required="required"` with no behaviour change.
- [X] Conditionally-required fields on `achievementDescription/_form.gsp` are marked but not announced. The JS
  `toggleFields` (now 135-138) adds `.required` to `.esType` / `.agType` / `.grType` as the achievement type
  changes, so the asterisk appears and disappears correctly, but the controls inside never gain `required` or
  `aria-required` — so a screen-reader user is never told those fields became mandatory. The file previously carried
  two commented-out lines attempting exactly this with `.prop('required', on)`; they were removed with the sweep,
  because native `required` on a field inside a `d-none` group makes the form unsubmittable with a non-focusable
  validation target. **Completed 2026-09-29** by toggling `aria-required` in `toggleFields` alongside the
  `.required` class.
- [X] `report/userReport.gsp` 30 — `<label for="dateSelect">` points at an element that does not exist; the date
  range is two inputs (`dateStart` / `dateEnd`) and there is no `dateSelect` id on the page. The label is therefore
  unclickable and unassociated. Found 2026-09-28. **Completed 2026-09-29**
- [X] Date inputs are `type="text"` `required` with no `pattern` and no visible format hint, while the server parses
  `dd/MM/yyyy` (`NewsItemController` 122–124, 205–207). A typed `2026-03-01` fails server-side and, per the `has-error`
  item, renders no feedback. Fold into the field-level validation item. **Completed 2026-09-29** by adding a
  literal `dd/MM/yyyy` hint + `pattern` on the input, and server-side parse error handling that attaches a field-level
  bean error instead of throwing.
- [X] `report/userReport.gsp` 31/39/49 and `report/projectSummary.gsp` 24 put
  `input-group` and `col-*` on the same element (latent layout bug), and use BS3 `col-sm-offset-3` instead of
  `offset-sm-3` (currently a no-op). Line numbers corrected 2026-09-28 — the item said 68/76/86, which predate the
  datepicker task's deletions. `userReport.gsp` 43 also carries `col-md-9` on the select *inside* the `col-md-8`
  input-group, which is the same defect a level down. **Completed 2026-09-29** by moving grid classes to wrappers,
  retaining existing widths, replacing `col-sm-offset-3` with `offset-sm-3`, and dropping the nested `col-md-9` on
  the select.
- [X] `report/userReport.gsp` — BS3 residue left in place during the date picker task: `input-sm` at **32, 34 and 43**
  (class has no CSS since BS4). Line numbers corrected 2026-09-28; the item said 69/71/80. The `.float-right` half of
  this item is **already resolved** — the page `<style>` block (9–11) is now empty, so the absolutely-positioned
  redefinition of the BS3 float utility is gone; nothing to rename. **Completed 2026-09-29** by removing `input-sm`
  from the two date inputs and the tag select.
- [X] `accept` attributes on the native file inputs. Implemented 2026-09-28 from endpoint `allowedMimeTypes`.
  Scope: 17 native file inputs in total, with 15 updated and 2 pre-existing (`achievementDescription/_form.gsp`,
  `picklist/wildcount.gsp`).

  | Input                                                   | Endpoint                                     | Server list                                            | Implemented `accept`                                |
  |---------------------------------------------------------|----------------------------------------------|--------------------------------------------------------|-----------------------------------------------------|
  | `newsItem/create.gsp` 81, `edit.gsp` 107                | `NewsItemController` 144 / 226               | `image/jpeg, image/png`                                | `image/jpeg,image/png`                              |
  | `institutionAdmin/uploadInstitutionImageFragment.gsp` 9 | `InstitutionAdminController` 475             | `image/jpeg, image/png`                                | `image/jpeg,image/png`                              |
  | `project/editBannerImageSettings.gsp` 38                | `ProjectController` 951                      | `image/jpeg, image/png`                                | `image/jpeg,image/png`                              |
  | `project/editBackgroundImageSettings.gsp` 44            | `ProjectController` 990                      | `image/jpeg, image/png`                                | `image/jpeg,image/png`                              |
  | `tutorials/create.gsp` 83, `edit.gsp` 100               | `TutorialsController` 155 / 280              | `application/pdf`                                      | `application/pdf,.pdf`                              |
  | `task/loadTaskData.gsp` 39                              | `uploadTaskDataFile` 581                     | `text/plain, text/csv`                                 | `.csv,text/csv,text/plain`                          |
  | `task/uploadDataFileFragment.gsp` 7                     | `uploadStagingDataFile` 551                  | + `application/octet-stream, application/vnd.ms-excel` | `.csv,text/csv,text/plain,application/vnd.ms-excel` |
  | `task/selectImagesForStagingFragment.gsp` 10            | `AjaxController` 654 **or** 659              | image **or** audio                                     | conditional — see below                             |
  | `picklist/manage.gsp` 136                               | `PicklistController.uploadCsvFile` 43        | **none**                                               | `.csv,text/csv,text/plain`                          |
  | `template/manageFields.gsp` 37                          | `TemplateController.importFieldsFromCSV` 508 | **none**                                               | `.csv,text/csv,text/plain`                          |
  | `landingPageAdmin/editImage.gsp` 35                     | `LandingPageAdminController` 146             | **none**                                               | `image/jpeg,image/png`                              |
  | `frontPage/edit.gsp` 150, 182                           | `FrontPageController` 104 / 135              | **none**                                               | `image/jpeg,image/png`                              |

    - Always list file extensions alongside the MIME types for the CSV uploads. Browsers report `.csv`
      inconsistently (Windows commonly sends `application/vnd.ms-excel`), which is precisely why
      `uploadStagingDataFile` tolerates four types where `uploadTaskDataFile` tolerates two.
    - **The staging input must be conditional.** `digivol-stageImage.js` 137 chooses the image or the audio endpoint
      from `config.isAudioProject`, so one fixed `accept` would be wrong for half of all projects. Note
      `isAudioProject` is only passed by the `staging` action (`TaskController` 484-493) and does **not** reach this
      fragment, so derive it from `projectInstance.projectType` instead. Image list is
      `image/jpeg,image/gif,image/png`; audio is the six types at `AjaxController` 659. The image endpoint's list
      also contains `text/plain`, which appears to be resumable-chunk handling rather than an intended upload type —
      leave it out of `accept`.
    - **Four of these endpoints have no server-side type check at all** (`PicklistController.uploadCsvFile`,
      `TemplateController.importFieldsFromCSV`, `LandingPageAdminController` 146, `FrontPageController` 104 and
      135), so the Prompt's caveat "server-side checks must stay" has nothing to keep there. `accept` is a picker
      filter and is trivially bypassed, so adding it to those four must not be mistaken for constraining them — see
      the Phase 8a upload-security item.
- [X] `achievementDescription/_form.gsp` 88 now uses `accept="image/jpeg,image/png"`, matching
  `AchievementDescriptionController` `allowedMimeTypes`.
- [X] `uploadTaskDataFile` (`TaskController` 581) CSV MIME handling was aligned with staging upload handling to avoid
  platform-dependent rejects for Windows `.csv` uploads reported as `application/vnd.ms-excel`.
- [X] `achievementDescription/_form.gsp` line 83-84 - there is a whitespace gap inside the bordered control. The Upload
  button looks like it is taller than the control creating the whitespace. **Completed 2026-09-29** by switching the
  upload control to a Bootstrap button element (`<button class="btn btn-secondary">`) and updating
  `modules/_forms.scss` so the native file selector button fills the file control height.
- [X] `TranscribeTagLib` 320 — the `FieldType.radio` branch emitted `class: 'form-control'` on a `g.radioGroup`.
  **Completed 2026-09-30** by switching radio inputs to `form-check-input`, wrapping each option in
  `form-check` + `form-check-label`, and restoring `cssClass` propagation in the same `switch` so mandatory
  classes are preserved on both checkbox and radio branches.

#### 4. Chrome: navbar, breadcrumbs, footer

*Global; touching it mid-page-work would invalidate page screenshots.*

- [X] Navbar fixes
    - [X] Main Navbar background should be white
    - [X] Condensed nav doesn't line up with top of the page and it should centered (left half is the back button, right half is the title and profile drop down)
    - [X] Breadcrumbs are not vertically centered in its section.
    - [X] Breadcrumbs - truncate long project names, add ellipsis in middle of breadcrumb trail so we see the start and end
        of the name, and add `title` attribute for full name on hover.
    - [X] `.digivol-logo { font-size: 0.5rem }` (`layouts/_nav.scss` 26)
      - The element's only child is a block-level `<img>` at `width: 100%`, so this declaration appears to be dead or a
      whitespace-collapse hack.
- [X] Footer logo image has the red bar on the right of the image. This was fixed for the logo in the navbar but not the footer.

#### 5. Page-level layout fixes

*Consumes the conventions from groups 2–4.*

- [X] Project index page with info cards
  - [X] Add a card background with transparency to the container div for the project info. If the project has a background image, the buttons and some text are unreadable.
  - [X] Widen the progress bar to the full width and put statistics in info cards underneath (e.g. Volunteers, Tasks, Transcribed, Validated, etc.).
    - Completed 2026-09-30 by adding a translucent `project-info-panel`, rendering the progress bar full width, and moving the summary counts into Bootstrap cards.
- [X] Institution index page with info cards
  - [X] Widen the progress bar to the full width and put statistics in info cards underneath (e.g. Volunteers, Tasks, Transcribed, Validated, etc.) similar to the project index page.
    - Completed 2026-10-01 by rendering the institution stats as Bootstrap cards on `institution/index.gsp` and `institution/list.gsp`.
- [X] Institution/Project/Custom landing page lists
  - [X] `institution/list.gsp`
    - [X] each row should be 2 cards - modernise the cards with accent like project index?
      - Completed 2026-10-01 by switching the institution list to the shared stat-card style and per-card metrics.
  - [X] `institution/index.gsp`
    - [X] Grid layout settings icon should be on the right side of the card, not the left and over the top of the image.
    - [X] Grid layout, project image is 404/broken - possible bug with `digivol-image-resize.js`
    - [X] Stats card layout at this size for consistency?
      - Completed 2026-10-01 by aligning the institution page stats with the project-summary card pattern.
  - [X] `project/list.gsp` 
    - [X] Grid layout settings icon should be on the right side of the card, not the left and over the top of the image.
    - [X] Table layout image does not resize correctly.
  - [X] `project/customLandingPage.gsp` - Mirror updates to `project/list.gsp` for the grid layout settings icon and table layout image resizing.
  - Note: table conventions now land in group 7, i.e. after this group. Expect to re-touch the table-layout items
    above once the convention exists; the rework was accepted on 2026-09-25 rather than holding a table item here.
- [X] Navbar disappears between 1400px and 992px.
- [X] Review Index page
  - [X] Check News display
  - [X] Fix honourboard/contributor styles - Modernise layout with BS5
- [X] `stats/index.gsp` Updates
  - [X] Tab background colour is not correct (should be white)
  - [X] Card header needs a padding-top. Determine if this is a BS5 issue or a custom CSS issue.
  - [X] As does .container (or p tag). See `stats/index.gsp` line 23-27
- [X] Template edit collapsable list - each list should be the width of the page
- [X] Custom landing page admin
  - [X] Modernise index page - remove description and fix action buttons. Landing page name fontsize is too large. Bring in line with other admin lists (i.e. expeditions.)
  - [X] Add a confirmation when deleting a custom landing page. Currently it deletes without confirmation.
- [X] Update edit action icons from fa-edit to fa-pencil (consistency)
  - [X] Update news item edit page delete image button to no icon and btn-outline-delete.
  - [X] Add btn-outline-secondary to `user/adminList`
  - [X] Update any occurrences of fa-trash to fa-times.
- [X] Audio/Wildlife Spotter edit template animals needs fixing
- [X] Questionaire template is broken (BS5 requires data-bs-target / data-bs-slide-to)
    - Note 2026-09-25: a *second*, unrelated break on these templates — a bootbox 3 `confirm` signature that had been
      throwing — was fixed with the modal work. The carousel data attributes are still outstanding.
- [X] `bvp.alert` titles every message dialog "Message" and `bvp.confirm` titles every confirmation "Please confirm".
  Bootbox rendered no header at all for these, so all 40 sites have gained a title bar. Cosmetic, but it is new text
  on 40 dialogs and some messages already begin with their own `<h3>` or `<strong>Warning!</strong>`
  (`transcribe/wildlifespotter.js` 448, `transcribe/audiotranscribe.js` 563, `transcribe/cameratrap.js` 570,
  `template-config.js` 522).
- [X] Large lists migrate to list groups with overflow
  - [X] `template/edit.gsp`
  - [X] `leaderboard/index.gsp`
  - [X] `stats/index.gsp` (Downloads tab)
  - [X] `label/editCategory.gsp` (View tag usage)
- [X] Consistency on edit pages. Remove edit button, make item name a link.
- [X] Updated broken admin task list
  - [X] Task list grid mode layout
  - [X] Task show details needs refresh
- [X] notebook-2 design system alignment (forum, user/show, user/achievements, tutorials, newsItem/index)
  - These pages load `forum-2.scss` / `notebook-2.scss` / `tutorials-2.scss` /
    `news.scss` **in addition to** digivol.css, as a last-loading overlay.
  - [X] News Items
    - [X] Update index and item pages for BS5.
    - [X] Add image caption field to news item.
    - [X] Add help text to content editor field to indicate the first 2 paragraphs will be displayed as lead text.
    - [X] Update news item on home page to display lead text and image caption.
  - [X] Forum
  - [X] Notebook
  - [X] Tutorials
- [X] Restyle the angular-ui-bootstrap 1.3.3 datepicker popup used by `stats/index.gsp`. Its compiled datepicker
  template already uses BS5 button classes; scoped rules in `admin-stats.css` style the calendar and replace missing
  Glyphicon chevrons with Font Awesome icons. No `uib-timepicker` usage is active in the app.

#### 6. Accessibility sweep

*After the markup settles, so none of it is done twice.*

- [X] Keyboard inaccessible buttons/a11y
    - [X] `fieldHelp` uses `<button type="button">` controls (not keyboard-inaccessible anchors) in
      `TranscribeTagLib` and `VolunteerTagLib`. **Completed 2026-10-21**.
    - [X] `newsItem/manage.gsp` 119 checklist note was stale: current code already uses `<button>`
      (`.delete-news-item`), not `<span class="btn">`. **Verified 2026-10-21**.
    - [X] `.ct-well .btn:focus { outline: none }` was replaced with keyboard-visible `:focus-visible`
      rules in transcribe styles (`audiotranscribe.css`, `wildlifespotter.css`, `cameratrap.css`).
      **Completed 2026-10-21**.
- [X] Upload progress and status regions are now announced: `#uploadingMessage`
  (`task/selectImagesForStagingFragment.gsp` 26) and `#upload-progress`
  (`achievementDescription/_form.gsp` 95) now expose `role="status"` / `aria-live="polite"` with atomic announcements,
  and the badge upload flow announces start/complete/failure states. **Completed 2026-10-21**.
- [X] Confirm whether `task/selectImagesForStagingFragment.gsp` is still reachable.
  `submitStagingFiles(...)` has no in-repo implementation, so this may be dead modal code retained from a previous upload path.
- [X] `landingPageAdmin/editImage.gsp` no longer auto-submits on file `change`.
  Upload now requires an explicit `Upload` click (`btn-secondary`), and flash status is announced via a polite live
  region. **Completed 2026-10-21**.
- [X] `PaginationTagLib` accepts an `ariaLabel` attribute that no call site passes — every paginator uses the default
  "Pagination". Added during the rewrite in anticipation of pages with two paginators; that case exists
  (`forum/index.gsp` 71/220, `user/show.gsp` 135/238) but both currently emit the same name. **Completed 2026-10-21**.

#### 7. CSS ownership, consolidation & dead code

*Last: pure consolidation of whatever survives groups 1–6.*

- [X] Standardise table styles. Moved here from group 2 on 2026-09-25: the work is an ownership question, not a
  component one. **Completed 2026-11-04:** removed bare table-element styling from
  `notebook-2/_global.scss` and scoped the responsive table/card presentation to `.task-history-table` and
  `.badge-list-table` in `_notebook.scss`; replaced all 15 `table-condensed` uses with `table-sm`; applied Bootstrap
  table classes to the remaining data/summary tables and removed one duplicate `table-striped`. The group 5 project-list
  "table layout" is a div/card layout, not an HTML table, so it needed no retouching.
- [X] Remove dead forum-2 styles. No GSP references `forum-2.scss`; it is the only importer of
  `notebook-2/_forum.scss`, whose `.forum-posts-table` and `.forum-expeditions-table` selectors also have no GSP
  matches. Confirm there is no runtime or external entry point, then delete both files.
- [X] Audit the table rules in `forum.css`. It is linked by `forum/markdownHelp.gsp`, but no GSP uses the
  `table.forum-table` selectors (`.forum-table-topic--no-topic` is a separate span class).
    - Prompt: "Confirm no runtime-generated or externally supplied forum markup uses these selectors, then remove the
      unused table rules from `forum.css`."
- [X] `.custom-search-input` component CSS still lives in `layouts/_nav.scss`
  163–230, not `modules/_search.scss`, which holds only two media queries and
  `#btnSearch`. The search-forms task recorded the move as done; only the responsive overrides actually moved. The
  conventions section names `modules/_search.scss` as the owner, so the file and the doc currently disagree.
- [X] `modules/_search.scss` — the `$screen-md`–`$screen-lg` media query still carries four `!important` declarations
  inherited from `_nav.scss`. With the float now scoped to `.body`, check whether any are still needed.
- [X] `.card-filter { margin-top: -12px }` (`modules/_components.scss` 349) exists to compensate for the floated,
  fixed-width search pill. Re-check whether it is still required now that the admin pages no longer use that wrapper.
- [X] Remove `digivol-custom.css` as a post-SCSS override: tokenise retained font sizes, move live rules into SCSS, and
  delete obsolete selectors and redundant styles. `digivol.css` now loads `main` without a later custom stylesheet.
- [X] Consolidate primary-colour lookup in `layouts/_commonCss.gsp`. Resolve `page.primaryColour` once, with the
  existing `#d5502a` default, and reuse the raw hex for both the `theme-color` meta tag and `--brand-primary`.
  The earlier note about four lookups and `hexToRbg` was stale; the layout had two lookups and no `hexToRbg` call.
- [X] Rename eyebrow styles so they stop looking like heading overrides. `h2.heading`, `.pre-header`,
  `h2.body-heading` and `.modal h5` are uppercase, letter-spaced eyebrow styles, not heading sizes. The live page
  headings now use `.eyebrow`; About-page section labels use `.eyebrow--body` to retain their distinct typography.
  The dark-section color rule and modal heading appearance are unchanged. No current GSP uses `.pre-header`, and the
  referenced `notebook-2/_newsItems.scss` is absent from this repository.


#### 8. Manual review (no AI)

*Run against the finished conventions, not before.*

- [X] Transcribe pages
  - [X] Review each transcription template view (manually, no AI).
    - [X] `transcribe/transcribe-validation.js` now applies Bootstrap 5 `is-invalid` on the input control for
        **Error** messages, and no longer adds error/warning classes to `.form-group` wrappers.
      - Decision (2026-12-03): keep the warning tier as **alert-only** output (no custom `is-warning` control class).
        Transcribe warnings still appear via appended `alert` messages; only errors add field border styling.
    - [X] Heading semantics / document outline 
      - `<h4>Step 1</h4>`, `<h4>EITHER</h4>`, `<h4>OR</h4>` in the specimen/label transcribe templates are layout labels,
        not headings, and create empty outline levels.
    - [X] transcribe/templateViews/journalTranscribe - section 3 move to container-fluid.
  - [X] **Inspect the 2026-09-24 `.well` → `.card` conversions.** 25 containers that rendered flat now draw a border
    and background. Highest risk: `admin/tools.gsp` and `admin/mappingTool.gsp`, where the new cards sit inside an
    existing `.card` > `.card-body` (card-in-card); and the 10 transcribe sections, which also gain the
    `.transcribeSection .row` gutters that were previously inert.
- [X] `_dateWidget.gsp` 16 and 48 — `(from)` / `(to)` are bare text in a `col-md-3`, not `<label>`s, and the six inputs
  are identified by placeholder only. Fold into the transcribe pages task.
- [X] Review form layout on all admin pages (No AI)
- [X] **Unrestricted file upload on four admin endpoints, with an attacker-controlled saved filename.** Found
  2026-09-28 while deriving `accept` attributes. Security, not styling — does not belong in Phase 8.
  - `FileUploadService.uploadFile(File, MultipartFile)` (57-61) names the stored file `f.originalFilename`
    **verbatim** — no sanitisation, no extension allow-list, no path-segment stripping. Reached from
    `FrontPageController` 104 (hero image) and 135 (`addLogoImage`, via `uploadImages`), and
    `LandingPageAdminController` 148 (hero image), all through the two-argument `uploadImage`. The three-argument
    overload (47-55) is safe by comparison because each caller supplies a `renameFile` closure that builds the
    name from a content hash.
  - None of those four endpoints checks `getContentType()`, and neither does
    `PicklistController.uploadCsvFile` (43) or `TemplateController.importFieldsFromCSV` (508). The six
    controllers that *do* check (`NewsItem`, `Tutorials`, `Task` ×2, `Project` ×2, `InstitutionAdmin`,
    `AchievementDescription`, `Ajax` ×2) establish the pattern these are missing.
  - `FileUploadService.extension(MultipartFile)` (85-91) falls back to the extension of the **user-supplied**
    `originalFilename`, then to `'jpg'` — so even where the name is rebuilt, the extension can still come from the
    uploader.
  - Separate bug in the same method: `uploadImage` 40 guards `mpf.name.length() > 255`, but `name` is the *form
    field* name, not the filename. The 255-character limit it is trying to enforce never applies to
    `originalFilename`.
  - Completed 2026-12-04: two-argument `uploadFile` now uses hash-based names (same shape as the closure overload),
    `uploadImage` enforces filename length against `originalFilename`, and content-type allow-lists were added for
    the previously unguarded upload actions (`FrontPageController` hero/logo, `LandingPageAdminController` hero,
    `PicklistController.uploadCsvFile`, `TemplateController.importFieldsFromCSV`, and `TemplateController.uploadSpotterFile`).
- [X] `LandingPageAdminController.save()` 106-118 chains to `create`/`edit` with model key **`landingPage`**, but
  `landingPageAdmin/_generalForm.gsp` reads **`landingPageInstance`** — and reads it without safe navigation
  (`landingPageInstance.title`, line 8). On a validation failure the bean is therefore null and the form should throw
  rather than re-render with errors. Found 2026-09-28 while migrating that form to `is-invalid`; the new field-level
  feedback on that page cannot work until this is fixed, since the bean never reaches the view.
  - Prompt: "Confirm by submitting the landing-page form with a blank required field, then align the model key.
    Check `saveProjectLabels()` 65-69 for the same mismatch."
  - Completed 2026-12-04: `save()` and `saveProjectLabels()` now chain with `landingPageInstance`, and
    `create()`/`edit()` now read `chainModel.landingPageInstance` (with fallback to `chainModel.landingPage`) so
    validation failures reliably re-render with field errors.
- [X] `admin/manageUserRoles.gsp` The institution or expedition is required for a role but the form toggles between
  selects depending on the radio buttons. Fix so that the toggle action switches the required between the selected
  select.
- [X] Open Institution tutorials when navigating from expedition/task.
  - Completed 2026-12-04: tutorial links from expedition and task navigation now open
    `tutorials/index` with `institutionId`, and the tutorials page auto-opens the matching institution modal when
    that query parameter is present.

#### Open decisions

Each needs an answer before the group it blocks starts. All still ship this release — deciding is the work, not
deferring.

- [X] Design decision: should required-field labels be bold? **Decided 2026-09-28: no — asterisk only.** A
  `.form-control.required .form-label { font-weight: bold }` rule existed but had never matched (`.form-label` is
  never a descendant of `.form-control`), so it was deleted rather than silently activated. Reinstating it as
  `.form-group.required .form-label` would have been a new visual convention nobody had seen, and weight alone is
  not an accessible signal. The asterisk plus the control's `required`/`aria-required` attribute carries the
  meaning. *(Unblocks group 3 — no longer blocking.)*

---

### Design conventions (established Phase 8)

The complete standalone reference is in [Bootstrap 5 Design Conventions](bootstrap5-design-conventions.md).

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

## Phase 8a — Behaviour bugs found during styling

**Objective:** Fix the non-styling defects surfaced while working Phase 8. Independent of the Phase 8 groups; can run in
parallel. Ships this release.

### Tasks

- [X] `TranscribeTagLib` drops `cssClass` for checkbox fields. Every other branch emits `"$cssClass form-control"`; the
  checkbox branch emitted only a class literal, so `validate[required]` was lost.
  **Completed 2026-09-30** alongside the Phase 8 group 3 radio item in the same `TranscribeTagLib` `switch` edit,
  with focused taglib-spec coverage for checkbox/radio class emission.
- [X] Replace JavaScript getLink() local functions and update doSearch() calls to use new bvp.getNewLink().
- [X] `picklist/show.gsp` 11 — `location.href = "?q=" + query` with no
  `encodeURIComponent`. Any `&`, `#` or `+` in the search term corrupts the query string. Every other `doSearch()` in
  the app encodes. Behaviour bug.
- [X] `admin/tools.gsp` 68–72 — buttons in a `<g:form>` with no `type="button"`, default to submit.
- [X] `frontPage/edit.gsp` — "Find an expedition" doesn't fill in the select. The handler (222–228) calls
  `bvp.selectProjectId()` then
  `$("#projectOfTheDay").val(projectId)`, but the select is populated by
  `<cl:projectSelectGrouped archiveFlag="${false}" inactiveFlag="${false}"/>`
  (49). If the chosen expedition is archived or inactive there is no matching
  `<option>`, so jQuery's `.val()` silently no-ops and the previous value stays.
- [X] Fix tooltips on wildlife spotter config (create/destroy on maximise/minimise)
- [X] layouts/transcribeTool - Update layout, it's all over the place - DEPRECATED
- [X] Project edit - Auto complete field shows double text with options
- [X] Project admin task list, thumb view - Thumbnails are down in a single column, not across the page
- [X] Project/staging - add field modal broken, 'Identifier 'bvp' has already been declared'. This occurs on transcribe pages too.
- [X] Template/manageFields - Move to any position is 1 index out (enter 3, it moves to 2).
- [X] Archived projects - Only allow task/showDetails view. Do not allow transcribe/validate once project is archived. 
- [X] `user/edit.gsp` 81 — the "User Id" field renders `<g:textField name="transcribedCount" …>`, a copy-paste
  duplicate of the field three rows above. Its `<label for="userId">` therefore points at nothing, and the page emits
  two controls with `id="transcribedCount"`. It is `disabled`, so nothing is submitted and no data is corrupted, but
  the label is unclickable and the duplicate id is invalid HTML. Found 2026-09-28 during the `is-invalid` migration.
- [X] Narrow the migrated forms' dismissible notification alerts to object-level errors using `<cl:globalErrors>`,
  leaving field errors beside their controls. Preserve validation errors and form model data on failed saves and stale edits.

---

## Phase 9 - NTH

**Objective:** Fix remaining issues if there is time. Otherwise, defer to next release.

### Tasks

- [ ] Code duplication extraction.
  - [ ] transcribe/templateViews/journalTranscribe.gsp navigation buttons
  - [ ] copy-from-previous-task widget (7 copies)
  - [ ] mapping tool (5)
  - [ ] project filter blocks (3)
  - [ ] newsItem/edit and newsItem/create
- [ ] Task history status badges derive their CSS class from a translated label
  (`user/show.gsp:190`).
    - `getNotebookTaskList` bakes the *display* string into the SQL via
      `getTaskStatus()` (`TaskService.groovy:1584-1591`), which reads
      `status.validated` / `status.invalidated` / `status.transcribed` /
      `status.saved` from `messages.properties`. The GSP then reverse-engineers a
      modifier out of it: `badge--${row.status.replace(" ", "-").toLowerCase()}`.
    - Two consequences. The badge silently loses its colour the moment a label is
      reworded or the app is viewed in a non-English locale, because the derived
      class no longer matches anything in `scss/modules/_badges.scss`. And the
      status comparisons at lines 184, 187 and 207 do a string match against
      `message(code: 'status.*')`, so the *business* logic that decides whether to
      show "by me" and whether the validate button reads "Review" or "Validate" is
      driven by presentation text.
    - Fix: promote the filter constants at `TaskService.groovy:1413-1415`
      (`FILTER_TRANSCRIBED`, `FILTER_VALIDATED`, `FILTER_SAVED`) to public static
      finals, return a machine-readable status key on each row alongside the
      display label, and have the GSP compare against — and build the badge
      modifier from — the constant rather than `message(code: ...)`.
    - Note the constants only cover three of the four statuses `getTaskStatus()`
      can emit; `invalidated` ("In progress", `badge--in-progress`) needs one too.
- [ ] Migrate modals not using wrapper `bvp.showModal()` / `bvp.confirm()` / `bvp.alert()`.
  - [ ] `label/editCategory.gsp` (2 modals)
  - [ ] `layouts/digivol-task.gsp`
  - [ ] `task/manageUploads.gsp`
  - [ ] `template/manageFields.gsp`
- [ ] Retire legacy `validate[required]` class emission from `TranscribeTagLib.getWidgetHtml()` (`cssClass` build,
  currently line ~215) after confirming no runtime transcribe dependency remains.
  - Prompt: "Verify `transcribeValidation` and any remaining transcribe JS selectors do not depend on
    `validate[required]`, then remove the class emission and update/extend tests."
- [X] `achievements/awards.gsp` Table is too large, add pagination and move the grant user form to the top. A search box wouldn't go astray either.
- [ ] Migrate current messages (`flash.message`) to newer overlay message system (see `newsItem/edit.gsp`)

---

## Tracking Log

- YYYY-MM-DD — Phase started/completed, notes, blockers, follow-up.
- 2026-08-06 — Phase 1 started.
- 2026-08-10 - Phase 1 completed. Bootstrap 5 assets loaded, Popper included, layout data attributes migrated.
    - Temporary bridge CSS added for float/text/img classes. No fatal JS errors on initial load; main nav collapse
      works.
    - Next: Phase 2 global markup migration.
- 2026-08-11 - Updated and fixed navbar styles, with mobile collapsable menu working. Verified no BS3 data attributes
  remain in layouts.
- 2026-08-12 - Phase 2 started. Global data attributes migrated in layouts and common partials.
    - Close button markup updated. Utility classes replaced where encountered.
- 2026-08-17 - No BS3 data attributes remain in layouts.
    - Core navigation and global dismissible UI function in BS5.
    - Ran JS legacy plugin grep; migrated active usages; deferred N deprecated-file hits. Legacy plugin API grep now
      returns comment-only hits in transcribe JS.
    - Started on Phase 3.
        - stats page migrated (panel->card, btn-default->btn-secondary, input-group-btn removed), exports/date filters
          verified.
- 2026-08-18 - Phase 3 continued.
- 2026-08-24 - Phase 3 continued:
    - Panel/button/input-group BS3 class cleanup completed (panel->card, btn-default->btn-secondary, input-group-btn
      removed).
- 2026-09-21 - Phase 8: "Standardise button styles" completed.
    - Established colour/size conventions (see Button conventions above). Provisional palette in
      `scss/base/_variables.scss` pending design sign-off.
    - Retired BS2/BS3 dead classes: btn-xs, btn-small, btn-mini, btn-default, icon-*, icon-white, bs3, btn-admin.
      Retired 2015 comp classes: btn-hollow, btn-load, btn-complete, btn-next.
    - Consolidated field help icon to a single CSS rule; taglibs now emit
      `class:'fieldHelp'` only. Removed duplicate rule from digivol-custom.css.
    - Removed global `.btn` size overrides and the `.input-group > .btn`
      sub-pixel margin hack (superseded by the `.custom-search-input` flex fix).
    - Fixed while in scope: project status filters were visible due to dead
      `hide` class; ~12 journal navigation buttons and several fragment buttons had no variant and rendered unstyled;
      two irreversible delete confirmations were styled `btn-primary` instead of `btn-danger`.
    - Duplication noted for later extraction: copy-from-previous-task widget (7 copies), mapping tool (5), project
      filter blocks (3), journal page navigation (7 — tracked in Phase 9).
- 2026-09-21 - Phase 8: "Standardise font sizes & breadcrumbs" completed.
    - Base typography decoupled from the BS3 leftover `scss/bootstrap/_variables.scss`.
      `html { font-size: 100% }` + `body { font-size: $font-size-body }` means the app now honours the user's browser
      font-size setting (WCAG 1.4.4). That file now has no typography consumers.
    - Added a `$font-size-*` rem scale in `scss/base/_variables.scss` and a global h1–h6 scale in
      `scss/modules/_typography.scss`. Page titles drop from 35–40px to 26px; hero headings opt in to 35px.
    - Fixed inverted hierarchy: `.a-feature h3` (14px) was smaller than
      `.a-feature h2` (22px) and is now scoped to `.progress-summary h3`.
    - Replaced ~25 hard-coded px font-sizes with tokens; only two icon-sizing exceptions remain.
    - Breadcrumbs: deleted the dead BS3 `<g:breadcrumb>` / `<g:breadcrumbLink>`
      tags from TwitterBootstrapTagLib (no call sites, emitted BS3 markup); fixed `.breadcrumb-list li .glyphicon` →
      `.fa` so separators get their intended spacing and colour.
    - Links: removed underlines globally; prose links (`p a:not(.btn)`) stay underlined
      because $link-color has only 1.1:1 luminance contrast against
      $body-copy (WCAG 1.4.1). Replaced `outline: none` with `:focus-visible`.
    - Correction to the button task: `btn-complete` was still present at project/index.gsp:105 (missed due to a
      truncated grep). Class removed; the CSS deletion was already correct since the rule targeted `.btn-primary`.
- 2026-09-22 - Phase 8: "Standardise form styles (inc bvp checkboxes)" completed.
  - Root cause: `.form-control { height: 25px }` in `modules/_components.scss`, which seven separate rules across four
    files existed only to undo (`digivol-custom.css` admin/forum/input-group patches, a page `<style>` in
    `template/audioTemplateConfig.gsp`, and two inline `style="height:32px"`). Removed the base rule and all seven
    patches.
  - New `scss/modules/_forms.scss` is now the single owner of form styling.
    `digivol-custom.css` has no form rules left.
  - Fixed `input-group`: removed `height: 38px` + `padding` from the flex wrapper, and un-nested `input-group` from
    `col-*` on the two newsItem datepickers (that combination was the reason for the
    `.input-group[class*="col-"]` patch in both files).
  - Checkboxes: 9 controls had the invalid `class="form-control"`, now
    `form-check-input`; `TranscribeTagLib` (`FieldType.checkbox`) likewise. Removed the
    `input[type='checkbox'].form-control` patch and two inline styles. Switch sizing moved from inline `1.5rem` to
    `.form-switch-lg`
    (`$font-size-xl`, 22px — 2px smaller, aligned to the scale).
  - Focus: removed three hand-rolled BS3 blue glows (a 16-selector BS2 list in
    `_components.scss`, plus duplicate `.admin` and `.forum` rules), all of which set `outline: 0`. Added
    `$focus-ring-color` (= `$link-color`) and themed `.form-control` / `.form-select` / `.form-check-input` focus to
    match `a:focus-visible`. `<select>` previously had no focus style at all because the old selector was
    `select[type="text"]`, which cannot match.
  - Deleted 48 `form-horizontal` and 3 `control-group` occurrences across 41 files (5 commits, split by area). Neither
    class has had any CSS since BS4; they were pure residue. Corrects the "~31" estimate in the initial audit, which was
    based on cap-truncated greps.
  - Deleted `.form-control.required .form-label` — `.form-label` is never a descendant of `.form-control`, so it had
    never matched.
  - Bugs fixed while in scope: duplicated `class="form-control form-control"`
    on the newsItem create datepicker; missing `</div>` in
    `project/editMapSettings.gsp` (three opens, two closes — the map row and alert were nested inside the form-group).
    Committed separately.
  - Correction to 2026-09-21: the button-styles entry records removing the `.input-group > .btn` hack, but `.input-group` itself retained a
    `height: 38px` + `padding: 6px 12px` override in `digivol-custom.css` until now.
  - Deliberately not done: `.form-group` retained rather than swept to `mb-*`     utilities (~400 call sites, no visual gain); `form-control` → `form-select`
    deferred; `has-error` → `is-invalid` deferred (adds feedback that doesn't exist today — a behaviour change, not a style fix).
- 2026-09-22 — Phase 8: "Standardise search form styles" completed.
  - Six visual treatments of one control reduced to three documented conventions: volunteer-facing (4 sites) now mirrors
    the navbar pill, admin (5 sites) now mirrors `task/list`'s `input-group` +
    `btn btn-sm btn-primary`, bare filter fields left bare.
  - Component CSS moved from `layouts/_nav.scss` to `modules/_search.scss`. It had 10 of its 11 call sites in page body
    content.
  - Removed the last fixed `height` on a `.form-control` (35px on the search input) — the Phase 8 form sweep missed it
    because it was in `_nav.scss`. The pill height is now `min-height` on the wrapper.
  - Retired four copies of `border-radius: 4px !important` scoped to
    `.custom-search-input` (notebook-2 `_newsItems.scss` plus three page
    `<style>` blocks) and the `border-radius: 0 !important` they were fighting. The unscoped `.btn` half of those rules
    is untouched and stays on the notebook-2 follow-up list.
  - a11y: 17 search/filter inputs had no accessible name (placeholder only)
    and 11 icon-only buttons had none either. All now have `visually-hidden`
    labels. Volunteer-facing search gained a real `<form role="search">`, replacing paired `keydown(13)` + `click`
    handlers with one `submit`
    handler, and `type="search"`.
  - Correction to the plan: the sign-off called for a GET `<form>` on the volunteer pages. Not done — every `doSearch()`
    hand-builds a URL carrying
    `mode`/`statusFilter`/`activeFilter`/`sort`/`order`, which a plain GET form would drop. The form intercepts `submit`
    and calls the existing JS.
  - `float: right` moved from the base rule to `.body`; in the navbar the element is a flex item, so it had always been
    a no-op there.
  - Deliberately not done: renaming `.custom-search-input`; notebook-2
    `.nav-dropdown` search fields; the BS2 locality/collectionEvent fragments.
  - **Correction, 2026-09-23:** this entry states the component CSS "moved from `layouts/_nav.scss` to
    `modules/_search.scss`". Only the responsive overrides moved. The `.custom-search-input` component block is still
    in `layouts/_nav.scss` 163–230; `modules/_search.scss` contains two media queries and `#btnSearch` and nothing
    else. Noticed while tracing an unrelated rule. See follow-up.
  - Correction, same day: the a11y labels were initially placed inside
    `.input-group`, which made the input `:not(:first-child)` and squared its corners (admin) and pulled it 1px over the
    pill border (volunteer). Labels moved outside the group. The pill additionally needed `overflow: hidden`, since the
    square inner control extends ~3px past a 10px arc at the corner.
- 2026-09-23 — Phase 8: "Fix pagination styles" completed.
    - Root cause: `TwitterBootstrapTagLib.paginate` emitted Bootstrap 3 markup (`<li class="prev|active|disabled">` +
      bare `<a class="step">`). BS5 styles
      `.page-item` / `.page-link`, neither of which was emitted, so `.pagination`
      contributed only `display: flex` and **every paginator in the app rendered as a row of unstyled inline links** —
      no boxes, borders, active or disabled state. The only surviving styling was an orange `color` from
      `digivol-custom.css` and `_commonCss.gsp`.
    - Taglib renamed `TwitterBootstrapTagLib` → `PaginationTagLib` and moved from the squatted `g` namespace to `cl`,
      resolving the startup warning
      "conflicting tags: ...TwitterBootstrapTagLib.g:paginate vs. ...UrlMappingTagLib.g:paginate". Deleted the
      `fixtaglib` config toggle and its `application.yml` stanza — it existed only to un-shadow the core tag by pulling
      `org.grails.plugins.web.taglib` out of the app context by bean name, and became unreachable once we stopped
      squatting. All 28 call sites converted to `<cl:paginate>`; internal `link(...)` calls qualified to `g.link(...)`.
      Emitted HTML was byte-identical at that commit, so the existing spec passed unmodified.
    - New `scss/modules/_pagination.scss` is the single owner. Deleted the three BS3 rules from `digivol-custom.css`
      (67–79, including two hard-coded
      `#d5502a`) and the five `.pagination` selectors from `_commonCss.gsp`
      (15, 16, 26, 27, 35). Institution branding now travels as a `--brand-primary`
      custom property rather than five repeated `<g:pageProperty>` calls.
    - Removed 22 wrapper `<div class="pagination">` (a flex container wrapping a flex container — which is why
      `div.pagination { text-align: center }` had never been able to centre the `ul`, leaving every paginator
      left-aligned where it was meant to be centred). Plus the stray `class="pagination foo"` at
      `project/_ProjectListDetailsView.gsp` 38 and a redundant `.text-center`
      wrapper at `template/list.gsp` 177.
    - Dropped `.pagination-list` from the 5 notebook-2 sites in favour of
      `.pagination-end`, and deleted `notebook-2/_global.scss` 178–199.
      `.pagination-list__item` and `--highlight` had never matched anything — the taglib has only ever emitted bare
      `<li>`. 20 lines of CSS that never applied.
    - Bugs fixed while in scope:
        - `prev=""` / `next=""` did nothing. The taglib used `attrs.prev ?: …`, and
          `""` is falsy in Groovy, so the fallback arrow always rendered. Three call sites (`institution/list` 135,
          `project/_ProjectListDetailsView` 39,
          `project/_projectListThumbnailView` 38) had been asking to hide the arrows since they were written. **Visible
          change on those three pages.**
        - The i18n lookup used `paginate.prev` / `paginate.next`, but
          `messages.properties` defines `default.paginate.prev` / `.next`. The lookup always fell through to the
          hard-coded `&laquo;` / `&raquo;`, making 15 translation files unreachable. **See follow-up — this changes the
          visible arrows to the words "Previous"/"Next" in English.**
        - `Math.round(Math.ceil(total / max))` → `Math.ceil(...)`.
    - a11y: added `<nav aria-label>`, `aria-current="page"` on the active step,
      `aria-label` on the prev/next links, and `aria-hidden="true"` on disabled arrow spans and the `…` ellipses. None
      of this existed; arrows announced as
      "link" with no accessible name.
    - `TwitterBootstrapTagLibSpec` (one test, asserting an exact BS3 markup string)
      replaced by `PaginationTagLibSpec` — 7 AAA cases covering first/last/single page, `total=0`, suppressed arrows and
      the ellipsis window. Structural assertions rather than one full-string compare, which is what let the old test
      encode BS3 markup unchallenged for years.
    - Deleted `$pagination-*` and `$pager-*` from `scss/bootstrap/_variables.scss`
      (436–470). Both blocks dead; six of the seven `$pager-*` values derived from
      `$pagination-*`, so they had to go together.
    - Correction to the Step 2 proposal: a `.pagination-wrapper` class was proposed for alignment. The actual split
      turned out to be 23 centred / 5 right, which didn't justify it — centring went on `.pagination` itself and the 5
      notebook-2 sites took a `.pagination-end` modifier. The 22 wrapper divs were deleted rather than renamed. Flagged
      as speculative generality at proposal time and confirmed as such at implementation.
    - Correction to the Step 2 audit: the `$pagination-*` block is
      `scss/bootstrap/_variables.scss` 436–454, not 440–449, and is consumed by
      `$pager-*` at 457–470. Deleting the range as originally given failed the Sass compile. The error came from
      grepping `$pagination-`, which returned the six
      `$pager-*` *consumers* and none of the definitions, making the block look 9 lines long. A grep for a variable name
      finds uses; the definition needs a separate look.
    - Also corrected: `template/list.gsp` 178 was recorded in the audit as having no wrapper. It had a `.text-center`
      div.
    - Note: the `.pagination` and `.pager` rules in
      `static-design/20151006/css/bootstrap.css` are precompiled Bootstrap 3.3.5, unrelated to our Sass and untouched.
      They go with the static-design removal.
- 2026-09-23 — Phase 8: "Fix date picker styles" completed.
    - Audit found **four** date libraries across 7 call sites and **zero** picker rules in the SCSS pipeline — every
      picker was styled entirely by a vendor stylesheet or not at all.
    - bootstrap-datepicker 1.9.0 vendored to `assets/lib/compile/bootstrap-datepicker/1.9.0/` with JS and CSS asset
      manifests. Removed 6 CDN `<link>`/`<script>` tags (unpinned, no SRI) from `newsItem/create`, `newsItem/edit` and
      `report/userReport` — all three are admin pages that previously broke if cdnjs was unreachable.
    - New `scss/modules/_datepicker.scss` is the single owner. Both `newsItem` page `<style>` blocks deleted outright,
      which also removed two copies of `.btn { border-radius: 4px !important }` — the exact pattern retired in the
      search-forms task, reintroduced since.
    - `report/userReport.gsp` 15–21 defined `.today, .active { font-weight: bold }` and a `cursor` rule on `.prev`,
      `.next`, `.day`, `.month`, `.year`, `.datepicker-switch` **unscoped**. `.active` is a Bootstrap class, so on that
      admin page the rule bolded every active nav item and `.page-item.active` — silently undoing part of yesterday's
      pagination work. Rules moved into `.datepicker` in the SCSS.
    - Trigger markup: `<span class="input-group-text">` → `<button type="button" class="btn btn-outline-secondary">`
      with `fa-calendar` and a `visually-hidden` label. The picker had been **keyboard-unreachable** on both newsItem
      pages. Handler rescoped from the page-wide `.input-group-text` to `.datepicker-trigger`.
    - `stats/index.gsp` dateRange template: dropped `form-inline` (removed in BS5, so the three groups had not been
      laying out inline), unwrapped three `<label>`s that enclosed block elements with no `for`, gave both icon-only
      trigger buttons accessible names and a matching size, `form-control` → `form-select`. The `uib-datepicker-popup`
      directive is untouched and its popup is still unstyled — see follow-up.
    - Deleted dead code: `digivol-custom.css` `.admin .grails-date select` (the app's only `<g:datePicker>` is
      `task/edit.gsp` 92, whose body has no `admin` class, so it had never matched) and `frontPage/edit.gsp` 230–232
      (no date field on that page). The latter closes half of the `form-select` follow-up, which had proposed fixing
      the block rather than deleting it.
    - Deliberately not done: jQuery UI `DateEditor` in `slickgrid.js` (self-contained, only consumer of jquery-ui.css);
      `_dateWidget.gsp` (a partial-date range widget, not a calendar); no `<cl:datePicker>` taglib — two call sites on
      near-duplicate pages does not justify one, and it was flagged as speculative generality at proposal time.
    - **Correction to the Step 1 audit:** it recorded 2 bootstrap-datepicker call sites. There are 3 —
      `report/userReport.gsp` was missed. The repo-wide grep capped at 20 results; the cap was flagged and narrower
      greps were run, but all of them targeted the *other* three mechanisms, so the original term was never re-run
      scoped. Only a literal `bootstrap-datepicker` search over `grails-app/views/**` returned the true set. Same
      failure mode as the `$pagination-*` miss on 2026-09-23: a capped grep flagged but not actually re-run for the
      term that mattered.
    - **Correction to Step 3:** the first pass at `newsItem/edit.gsp` dropped the
      `<g:set var="dateExpiresPicker" value="${newsItem?.dateExpires?.format('dd/MM/yyyy')}"/>` and bound the input to
      `params.dateExpiresPicker`, which is empty on a GET. The edit form rendered a blank, `required` expiry date —
      a data-loss risk, not a style bug. Caught on verification and restored before sign-off.
- 2026-09-23 — Phase 8: "Fix file upload browse button style" completed.
    - Root cause: the browse button was never Bootstrap's. A vendored jQuery plugin
      (`assets/lib/compile/bootstrap.file-input/`, 130 lines) wrapped every
      `<input type="file">` in `<a class="file-input-wrapper btn btn-default">`, hid the real input at `opacity: 0`,
      and **tracked the mouse to slide the invisible native button under the cursor** — a 2013 Firefox workaround.
      `btn-default` has had no CSS since BS4, so the wrapper rendered as unstyled text on all 15 upload pages.
    - Bootstrap 5.0.2 styles file inputs natively via `::file-selector-button`
      (`bootstrap.css` 2203–2250). The plugin was reimplementing, badly, a feature already in the vendored stylesheet.
      Deleted the plugin, its asset manifest, 14 `<asset:javascript>` includes and 15 `bootstrapFileInput()` calls;
      all 15 inputs are now `class="form-control"`.
    - **Visible change on 15 pages.** The button now reads "Choose File" / "Browse…" per the browser rather than
      "Browse", and the filename appears beside the button rather than inside it. Signed off before implementation.
    - Three competing sources of truth collapsed to one: `.btn-file` +
      `.btn-file input[type=file]` deleted from `digivol-custom.css` (26–44, including `font-size: 100px`,
      `outline: none` and `opacity: 0`); the plugin's runtime-injected `<style>`
      went with the plugin; the two `.file-input-wrapper { border-radius: 4px !important }` page blocks in
      `tutorials/create` and `tutorials/edit` deleted. That `!important` pattern has now been retired three times
      (search forms, date pickers, here) — it keeps coming back with copy-pasted upload blocks.
    - **Found mid-implementation, not in the audit:** Bootstrap's
      `::file-selector-button` negative margin is the negative of *Bootstrap's*
      `.form-control` padding, and `modules/_forms.scss` 27 overrides that padding to `5px 8px`. Adopting the native
      button without mirroring the margin would have left it overhanging the control border. The theming rule sets
      `margin: -5px -8px` to match. This also exposed that the same override makes `.form-control-sm` / `-lg` inert
      app-wide — new follow-up — resolved 2026-09-23: one size, modifiers retired.
    - a11y: 6 inputs had no `<label>` at all and one
      (`achievementDescription/_form.gsp` 74) pointed `for="badge"` at the hidden field rather than the file input, so
      clicking it did nothing. All fixed. The old wrapper was an `<a>` with no
      `href` — not focusable — so upload was keyboard-operable only by tabbing to an invisible, `outline: none` input.
      The native control is focusable and takes the standard `.form-control:focus` ring, which closes the
      `:focus-within` follow-up by deleting its cause rather than patching it.
    - Bug fixed while in scope: `type="file"` on 10 `<button>` elements across
      `template/audioTemplateConfig.gsp` and `template/wildlifeTemplateConfig.gsp`. Not a valid button `type`, so the
      HTML spec makes them default to **submit** inside their Angular forms. Changed to `type="button"`. Committed
      separately — behaviour, not styling.
    - `template/manageFields.gsp` and `task/loadTaskData.gsp` gained an
      `input-group` so their adjacent submit button stays inline; `form-control` is `display: block; width: 100%` and
      would otherwise have stacked them.
    - Two `accept` attributes added where the client already enforced the same rule two lines later
      (`_form.gsp` `image/*`, `wildcount.gsp` `.csv`). The other 13 inputs are a follow-up, not a silent fix.
    - Deliberately not done: no upload taglib — 15 call sites across 12 forms with different names, ids and
      surrounding layout, flagged as speculative generality at proposal time and confirmed at implementation;
      `ng-file-upload` 9.1.2 left alone beyond the invalid `type` (legacy, maintenance only); `picklist/wildcount.gsp`
      BS2 markup left to the BS2 sweep, only its input and label touched.
    - Verified with `./gradlew assetCompile`; `.form-control::file-selector-button` is present in the compiled
      `digivol.css`. Note a repo-wide grep for `btn-file` still returns hits in
      `build/assets/*.css` — those are stale hashed artifacts from earlier builds, not source.
    - **Correction to the Step 1 audit:** it reported 14 native file inputs from a repo-wide grep that silently capped
      at 20 results. The cap was flagged and the search re-run scoped by directory, which found a 15th
      (`landingPageAdmin/editImage.gsp`, the only `.btn-file` call site — the one page the task was named after).
      Third occurrence of this failure mode after the `$pagination-*` and `bootstrap-datepicker` misses. A capped grep
      must be re-run for the term that matters, not just for adjacent terms.
    - **Correction to the forms conventions:** the "Removed" list had banned
      `form-control` on a file input. True in BS3, wrong in BS5 — it is now the required markup. List amended.
    - **Smoke-test regression, fixed same day.** Whitespace gap under the browse button on file inputs inside modals.
      Cause: `modules/_components.scss` 883 carried a blanket BS2-era
      `.modal { select, input { margin-bottom: 10px } }`. Under the old plugin the real input was
      `position: absolute`, so that margin had no layout effect; as a normal in-flow block it applies. Replaced with
      `.modal .form-group { margin-bottom: 10px }` — spacing belongs to the documented `.form-group` unit, not to bare
      element selectors, which also hit `.input-group` children and break their alignment.
    - Deleted the counter-patch `.admin .modal input { margin-bottom: 0 }`
      (`digivol-custom.css` 168–170), which existed solely to undo the blanket rule on admin pages. Same
      patch-and-counter-patch shape as the seven `height: 25px` patches removed on 2026-09-22; this one survived that
      sweep because it is a `margin`, not a `height`.
    - Blast radius checked before the change: of the 10 modal-bearing views with form controls, 6 use `.form-group`
      and are unaffected; the other 4 (`template/manageFields`, `task/manageUploads`,
      `institutionAdmin/index`, `institutionAdmin/applications`) are all `<body class="admin">`, where the counter-patch
      already zeroed the margin — so the change is a no-op for them. The visible fix lands on non-admin modals, e.g.
      the upload modal hosted by `institutionAdmin/edit.gsp` (`<body>`, no `admin` class).
- 2026-09-23 — form-control sizing decision 
    - Standardised: one `.form-control` size. `.form-control-sm` / `-lg` are documented as inert and listed under
      "Removed — do not reintroduce".
    - Retired: nothing. A workspace grep found zero call sites outside this doc and the unloaded BS3 vendor CSS in
          `static-design/20151006/`, so the "delete the call sites" branch of the prompt was a no-op.
    - No code changed. `_forms.scss` 26–28 and the `::file-selector-button` margin at 37 are unaffected.
    - Corrected: the notes at 765 and 1027, which described the sizing question as open. 
- 2026-09-24 — Phase 8 task list restructured. Document change only; no code touched and **no items added, removed,
  merged or reworded**. Every bullet is verbatim from the previous revision.
    - The flat list of ~60 open items at one level was regrouped into eight headed work packages plus an Open
      decisions subsection, ordered as a dependency/efficiency sequence rather than a priority cut: legacy sweep →
      component standardisation → forms → chrome → page-level → a11y → CSS ownership → manual review. Shared
      conventions now land before the pages that consume them, dead markup is deleted before anything restyles it,
      and the stylesheet-ownership moves are last so no task is rebased mid-flight.
    - The 15 completed `[X]` items were collected under a **Completed** heading at the top of the section rather than
      left interleaved with open work.
    - Five non-styling defects moved verbatim to a new **Phase 8a — Behaviour bugs found during styling**:
      `TranscribeTagLib` checkbox `cssClass`, `picklist/show` encoding, `admin/tools` implicit submit,
      `frontPage/edit` expedition select, wildlife-spotter tooltips. The questionnaire carousel stayed in Phase 8
      group 5 — it is an unfinished BS5 data-attribute migration, not a pre-existing bug. Phase 8's "done when" is now
      about styling only.
    - One formatting correction, no text change: the `Prompt:` under "Field-level validation feedback is absent" was
      a top-level bullet, so it read as a separate task. It is now indented as a child of its item, matching every
      other prompt in the section.
    - Items whose resolution is a judgement call rather than an edit were gathered into **Open decisions**, each
      tagged with the group it blocks. They are decisions to take, not deferrals — everything in Phase 8 and 8a ships
      this release.
    - Known sequencing constraints recorded at the time of the restructure: the Bootbox-vs-BS5 and tag-taxonomy
      decisions block group 2; the `btn-sm` filter-button conflict and the angular-ui-bootstrap datepicker decision
      block the stats page in group 5; the required-label boldness decision blocks group 3.
    - Cross-references preserved where an item says "fold into X" (e.g. `_dateWidget.gsp` labels → transcribe manual
      review; `task/list.gsp` inline height → the `form-select` sweep; `notebook-reset.css` →
      digivol-custom consolidation). The referenced item is now in the same or a named group, so the pointer still
      resolves.
- 2026-09-24 — Phase 8 group 1: BS2 legacy sweep (grid, `.well`, form scaffolding) completed. `static-design/20151006/**`
  deliberately excluded — it is vendored BS3/BS2 with no `<link>` from the app and goes with its own deletion item.
    - **Nothing removed in this task had any CSS.** `.span1`–`.span12`, `.row-fluid`, `.well`, `.well-small`,
      `.well-sm`, `.controls`, `.input-block-level`, `.input-medium` and `.form` have zero rules in the SCSS pipeline
      (the only matches are commented-out blocks in `cameratrap.css` / `audiotranscribe.css` / `wildlifespotter.css`).
      Every "layout" they described had been inert since the BS4 upgrade, so **the visible change is the layout and the
      cards coming back**, not going away.
    - Grid: `locality/searchFragment` (2/4/1/5) and `collectionEvent/searchFragment` (2/2…/2 and 2/2/2/3/3) restored to
      `row` + `col-md-*`; both had been rendering as stacked full-width divs. The remaining nine sites were
      `row-fluid > span12` — a full-width wrapper around a full-width child — and were deleted rather than converted to
      `row > col-12` (`layouts/transcribeTool`, `picklist/images`/`wildcount`/`edit`, `journalTranscribe`). Only
      `task/showDetails` 64/170 became a real `.row`, because its children were already `col-*`.
    - `.well` → `.card` + `.card-body` at 25 sites. The 10 transcribe sections took `card transcribeSection` to match
      `TranscribeTagLib.getWidgetHtml` (634) and the already-migrated `singleSection`/`aerialObservations`/
      `genericLabels` views; they now also get the `.transcribeSection .row` gutters from `modules/_components.scss`
      934, which had never applied. Deleted the five inline paddings that existed to make wells look right
      (`user/edit` ×2 `padding: 10px !important`, `_taskSummary` `padding: 2px`), and moved three `margin-top: 10px`
      to `mt-2`.
    - `class="well-small"` with no `well` (`achievementDescription/index` 55, `landingPageAdmin/index` 59) was deleted
      rather than converted. `.well-small` was only ever a modifier — those two divs never rendered as wells, even in
      BS2, so carding them would have invented a panel that has never existed.
    - Form scaffolding: `form-inline` removed from all 5 sites (BS5 deleted the class, so none of them had been laying
      out inline) — the four admin forms took `d-inline-block` + `pe-2`, replacing `style="display: inline-block"`, and
      the dynamic-rows JS took `d-flex flex-wrap align-items-center gap-2`. `.controls` removed from 4 sites, not the
      1 recorded in the audit — see correction below. `input-block-level` ×2 and `input-medium` ×2 → `form-control` or
      nothing; `class="form"` deleted from `template/create` 30.
    - Deleted `notebookMainFragment.gsp`, `badgesFragment.gsp`, `recentTasksFragment.gsp` and six controller actions.
      `UserController.notebook()` (450) has only ever forwarded to `show()`, which renders the notebook-2 `user/show.gsp`;
      the fragments' sole caller was a commented-out `$.ajax` **inside `notebookMainFragment.gsp` itself**, and their
      `data-switch-tab` hooks have had no JS handler in the repo for years. `transcribedTasksFragment`,
      `savedTasksFragment` and `validatedTasksFragment` had no view file at all and would have 500'd if reached.
      Committed separately — behaviour, not styling.
        - Two traps in that deletion: `ALA_HARVESTABLE` and `SPECIES_AGG_TEMPLATE` **stay**, because
          `UserService.appendNotebookFunctionalityToModel` reads them as `UserController.ALA_HARVESTABLE`;
          `MATCH_ALL`, `FIELD_OBSERVATIONS` and `VALIDATED_TASKS_FOR_USER` went, as did
          `TaskService.getRecentlyTranscribedTasks` (579), whose only caller was `recentTasksFragment`. Also dropped the
          now-unused `SearchResponse` import and `freemarkerService` injection.
        - The dead action duplicated the live service almost line for line, down to the `log.debug` strings, which still
          read `notebookMainFragment.*` in `UserService` 839/855. It had also drifted: the dead copy counted distinct
          projects with a bare `countDistinct("project")` where the live one nests it under `task { }`.
    - Deleted the dead `layoutClass` payload from `_dynamicDatasetRows.gsp` 51/170. It was written into the JS `entries`
      objects and never read by `renderEntries()`, and its `?: 'span1'` default was the last `span1` in the app. **The
      DB column stays** — `_dateWidget.gsp` 3–7 reads `DMY`/`MDY`/`YMD` out of it, and of the 33 distinct
      `template_field.layout_class` values only one (`span6`) is a grid class. That row is inert now that the payload
      is gone; no migration written.
    - Bugs fixed while in scope: unclosed `<span class="transcribeSectionHeaderLabel">` in
      `observationWithGeoTranscribe` 84 and `observationDiaryTranscribe` 84 (the `</div>` closed it implicitly, so the
      "Shrink" link was inside the label span); BS2 `label.checkbox` wrapping its input in
      `collectionEvent/searchFragment` 63 and `cameratrapTranscribe` 23 → `form-check` with a real `for`;
      `task/exportOptionsFragment` 27 had its two buttons in an `.input-group`, which in BS5 joins them into a
      segmented control — now `d-flex gap-2`.
    - a11y while in scope: `Locality`, `Event date` and `Locality` were bare text in a grid cell on the two search
      fragments and are now `<label for>`; the wildcount image search gained a `visually-hidden` label and the
      documented admin `input-group` + `btn btn-sm btn-primary` markup.
    - **Correction to the Step 1 audit:** it reported one `.controls` div (`task/exportOptionsFragment` 28). There are
      four — `project/deleteAllTasksFragment` 12, `project/deleteProjectFragment` 13 and `cameratrapTranscribe` 22 were
      missed. The audit grep combined seven alternations in one pattern and hit the 20-result cap, so the three files
      that sorted after the cap never appeared. Re-running per-term found them. Same failure mode as the
      `$pagination-*`, `bootstrap-datepicker` and `btn-file` misses: **a capped grep must be re-run for each term, not
      just re-run narrower on adjacent terms.** Every count in this entry comes from a single-term grep.
    - **Correction to the Step 1 audit, second:** it listed `input-block-level` nowhere and `input-medium` only at
      `picklist/wildcount` 113/116. `input-block-level` has four sites (`picklist/images`, `picklist/wildcount`,
      `picklist/manage`, `achievementDescription/_form`); it surfaced only when the wildcount search block was opened
      for the well conversion.
    - Deliberately not done: `hide` → `d-none` (unchanged, still open in group 1); `.progress > .bar` in
      `picklist/wildcount` — a BS2 *component* with two JS consumers, moved to group 2 as a new item; re-indenting the
      bodies of the two large `admin/tools.gsp` blocks was done, so those two hunks are large in the diff despite being
      a two-line change.
    - Verified with `./gradlew compileGroovy` (BUILD SUCCESSFUL) and a div-balance check on every edited GSP.
- 2026-09-25 — Phase 8 group 2: three scope decisions taken. Document change only; no code touched.
    - **Modals: BS5 native, Bootbox retires.** The 2026-09-24 restructure recorded "Bootbox-vs-BS5" as blocking group
      2. Decided in favour of a single shared dialog helper over `bootstrap.Modal`, exposing `confirm` and `alert`
      only. bootbox 6.0.4 is vendored at `assets/lib/compile/bootbox/6.0.4/`, manifested by
      `assets/javascripts/bootbox.js` and pulled in by `digivol.js`, `digivol-transcribe.js` and
      `digivol-stageImage.js`. A helper rather than 30 hand-written modals: the call-site count is the justification,
      and the API is deliberately two functions so it cannot drift back into Bootbox's option-object surface. Two
      call sites already use that object form and convert by hand — `project/index.gsp` 367 (`bootbox.dialog`) and
      `admin/tools.gsp` 189 (`bootbox.confirm({…})`).
    - This also resolves the `aria-hidden` warnings item by deleting its cause rather than patching it.
    - **Tags: `.badge` with semantic modifiers**, in two vocabularies. The audit found the app has two unrelated kinds
      of tag wearing the same BS3 class. System status (archived, inactive, in progress, saved, transcribed,
      validated) is semantic and takes named modifiers. Label-category colour is chosen by an admin from the
      `LabelColour` enum (`base, green, red, yellow, blue, lightblue, orange, purple, darkgrey`, defaulting to
      `base`) and stored on `LabelCategory.labelColour`; it carries no meaning, so it keeps colour-named modifiers
      and needs no data migration.
    - **Tables move to group 2 → group 7.** See the item there for the reasoning and the accepted group 5 rework.
    - Found during the audit, to be actioned with the badge work:
        - `ProjectController.LABEL_COLOURS` (27) is dead. It feeds `catColourMap` (557), passed to the view as
          `labelColourMap` (540, 721) — **no GSP reads that model key.** The six-colour cycler assigned label
          categories a colour by list index, which the DB column superseded. Whole chain to be deleted, committed
          separately as it is controller code.
        - `.label` has had no CSS since BS4, so every tag in the app currently renders as unpadded body-coloured text
          on a colour block — the nine `.label-*` rules in `digivol-custom.css` 373–408 set `background-color` and
          nothing else. Migrating to `.badge` is therefore a **visible change on every page with a tag**, and a fix
          rather than a restyle.
        - `.badge { border-radius: 1em }` (`digivol-custom.css` 354) must move into the new SCSS with them — that
          file loads after the SCSS and silently wins.
        - BS5's `.badge` supplies `color: #fff`, so the palette modifiers need only `background-color`. Exception:
          `--yellow` (`#f0ad4e`) and `--green` (`#5cb85c`) fail contrast against white and take `color: #212529`.
        - Commented-out `label label-base` at `user/adminList.gsp` 103 — dead, delete.
    - Out of scope, recorded so they are not swept in by a `pill`/`badge` grep: `.pill--selected`, `.pill--reset` and
      the `.pill--*-unselected` set are filter-nav controls, not badges; `.badges` (`modules/_components.scss` 754)
      and the `.badge-list-*` block in `notebook-2/_notebook.scss` size achievement **images** and share the name by
      coincidence.
    - Audit caveat: the workspace grep capped at 20 results on `bootbox.`, `label-*`, `badge` and `pill`. Counts in
      this entry come from single-term greps; the modal call-site list must still be re-run per term before step 2
      edits, per the correction repeated on 2026-09-23 and 2026-09-24.
- 2026-09-25 — Phase 8 group 2: "Standardise modal styles" completed. Bootbox deleted; all modals are now BS5 native.
    - **The audit above understated the job, in the app's favour.** `bvp.showModal` / `bvp.hideModal` already existed
      in `assets/javascripts/bvp-common.js` as a wrapper around `bootbox.dialog`, carrying a
      `TODO: Replace with Bootstrap 5 native modals`. It has **52 usages across 37 files** — it is the app's primary
      modal mechanism, loading a fragment by URL. Because every one of those call sites talks to the wrapper and not
      to bootbox, reimplementing the wrapper internals on `bootstrap.Modal` converted all 37 files with **zero
      call-site edits**. The option surface (`url`, `id`, `title`, `size`, `className`, `backdrop`, `animate`,
      `centerVertical`, `buttons`, and the four lifecycle callbacks) is unchanged.
    - Direct bootbox usage was 43 calls: 23 `confirm`, 17 `alert`, 3 `dialog` (one of which was inside the wrapper).
      `bvp.confirm` and `bvp.alert` were added as thin wrappers and every call site converted.
    - **`confirm` no longer passes a boolean.** All 23 sites were `function(result) { if (result) { … } }`; they are
      now `function() { … }`. This is the one genuinely risky edit in the task — a missed site would leave `result`
      `undefined`, silently turning a delete button into a no-op. Verified by grepping for a `result`/`answer`
      parameter or guard within three lines of every `bvp.confirm`: zero matches.
    - Deleted `assets/lib/compile/bootbox/6.0.4/` (2 files), the `assets/javascripts/bootbox.js` manifest, 3
      `//= require bootbox` lines and **7 `<asset:javascript src="bootbox">` page includes** — the audit predicted
      only the 3 requires. `digivol-transcribe.js` and `digivol-stageImage.js` required bootbox but not
      `bvp-common`, so those two requires became `//= require bvp-common` rather than being dropped.
    - Bugs found and fixed while in scope:
        - **`transcribe/templateViews/questionnaireTranscribe.gsp` 304 called
          `bootbox.confirm(message, cancelLabel, okLabel, callback)`** — the bootbox 3 signature, removed in bootbox 4.
          `mapArguments` (vendored source, 906–922) throws `Invalid argument length` for more than 2 arguments, so
          **the "submit for validation anyway" confirmation on questionnaire templates has been throwing, not
          prompting, since the bootbox upgrade.** Rebuilt on `bvp.showModal` with its intended
          `okCaption`/`cancelCaption` labels, which had never reached the screen. This is a second, independent cause
          behind the group 5 "Questionnaire template is broken" item — that item is about the carousel data
          attributes and stays open.
        - `admin/tools.gsp` 187–188 read `data-confirm` / `data-cancel` into local variables that were never passed
          to bootbox. No markup in the repo sets either attribute (grep: 0 hits). Dead code, removed with the
          conversion.
        - `validationRule/list.gsp` 75 assigned to an undeclared global `_result` that nothing reads. Removed. The
          same line in `template/edit.gsp` 320 **is** load-bearing — it is a re-entry guard for a second click — and
          is preserved as `_result = true`.
    - `digivol-stageImage.js` 176 was the only `alert` with a dismiss callback (re-try the upload after re-login).
      Rebuilt on `showModal` with a button callback rather than adding a callback parameter to `bvp.alert`.
      `project/index.gsp` 367's tutorial `bootbox.dialog` likewise became `showModal({message})`, which is why the
      wrapper gained a `message` option for inline content — one option, one consumer each, rather than two new APIs.
    - a11y: the generated markup carries `aria-labelledby` pointing at the title, a real `.btn-close` with an
      `aria-label`, and `tabindex="-1"` on the root. The helper disposes the Modal instance and removes the element
      on `hidden.bs.modal`, so nothing is left in the DOM.
    - **Correction, same day.** This entry originally claimed the `aria-hidden` warnings were "resolved by deletion"
      of bootbox. They were not — reported still occurring on `#bvp-confirm`:
      *"Blocked aria-hidden on an element because its descendant retained focus."* The cause is Bootstrap 5.0.2
      itself, which sets `aria-hidden="true"` on the modal root while focus is still on the button that dismissed it;
      it is unrelated to bootbox and would have appeared on any native modal. Fixed by capturing
      `document.activeElement` before opening and, on `hide.bs.modal`, blurring any control still focused inside the
      modal and restoring focus to the opener — which is the correct focus behaviour regardless. The 8 hand-written
      page modals are not covered by this and are now a tracked follow-up. Lesson: "we deleted the library" is not
      evidence a symptom is gone; the symptom needs re-testing.
    - **Second correction, 2026-09-25.** The fix above was still incomplete: the warning was reported again on
      `#moveFieldModal` and `#bvp-confirm`, this time with the modal root *itself* holding focus
      (`Element with focus: <div.modal fade#moveFieldModal>`). The blur was working; the restore was undoing it.
      Bootstrap 5.0.2's `hide()` dispatches `hide.bs.modal` and only *then* calls
      `EventHandler.off(document, EVENT_FOCUSIN)` (`bootstrap.bundle.js:4532-4550`), so the focus trap is still armed
      while our handler runs: `opener.focus()` fires a `focusin`, the trap sees a target outside the modal and calls
      `element.focus()`, and focus lands on the modal root just before `aria-hidden` is applied. Restoration moved to
      `hidden.bs.modal`, where the trap is gone; the blur stays on `hide` because it must precede `aria-hidden`.
      Lesson: when a fix aimed at a warning leaves the warning in place, re-read *which* element it now names — the
      change of subject from a descendant to the root was the whole diagnosis.
    - Native `window.confirm()` swept at the same time, since the new convention forbids it. **8 sites across 7
      files**, not the 2 reported: `template/manageFields.gsp` 184 and 210, `forum/viewForumTopic.gsp` 104 and 115,
      `newsItem/edit.gsp` 147, `user/edit.gsp` 103, `picklist/edit.gsp` 48, `templateField/edit.gsp` 148. The first
      five were inline `if (confirm(…)) { … }` blocks and converted directly. The last three were
      `<g:actionSubmit onclick="return confirm(…)">`, where the browser dialog was load-bearing for form submission:
      these took the same re-entry-guard pattern already used at `template/edit.gsp` 319 — prevent default, confirm,
      then re-click the submit input so Grails still receives the `_action_delete` parameter. `picklist/edit.gsp`
      had no script block and gained one. Left alone: `codemirror/5.0/addon/search/search.js` 61, vendored.
    - `bvp.hideModal()` was `bootbox.hideAll()`. The first rewrite used `document.querySelectorAll('.modal.show')`,
      which would also have closed the 8 hand-written page modals — a behaviour widening. Corrected before commit to
      track only elements the helper opened.
    - Verified with `./gradlew assetCompile` and `./gradlew compileGroovy`, both clean, and a repo-wide grep for
      `bootbox` returning **0** source hits. Note `build/assets/*` still contains bootbox in stale hashed artifacts
      from builds before 2026-09-25; same artefact-vs-source distinction recorded for `btn-file` on 2026-09-23.
    - Deliberately not done: the 8 hand-written `.modal` blocks in GSPs are untouched — they are page markup, not
      library usage, and restyling them belongs with the alert/table work. No modal taglib.
- 2026-09-25 — Phase 8 group 2: "Tag styles" completed for the BS3 `label` half. New `scss/modules/_badges.scss`.
    - **This was a bug fix, not a restyle.** `.label` has had no CSS since Bootstrap 4, and the only rules the app
      had were nine `.label-<colour>` blocks in `digivol-custom.css` setting `background-color` and nothing else. So
      every tag in DigiVol — project status, task status, label categories, counters — has been rendering as
      unpadded, body-coloured text on a bare colour block. **Visible change on every page that shows a tag.**
    - 27 `label label-*` sites migrated across 17 views plus `VolunteerTagLib` 382–395. Two modifier vocabularies,
      per the conventions section: semantic status, and a palette mirroring the `LabelColour` enum.
    - The palette values moved verbatim from `digivol-custom.css` 373–408 so label-category colours are unchanged;
      only the missing box model is new. The `.badge` radius moved with them from the same file, which loads after
      the SCSS and would otherwise have kept winning; it was dropped from the inherited `1em` pill to `0.5em` on
      review the same day, the pill being the older style.
    - Contrast fixed while in scope: `--yellow`, `--green`, `--inactive` and `--validated` take `color: #212529`.
      BS5's `.badge` forces `color: #fff`, which against `#f0ad4e` and `#5cb85c` is ~2.2:1 and ~2.4:1 — below WCAG
      1.4.3. Signed off before implementation.
    - Inconsistency fixed while in scope: `institution/index.gsp` 60 rendered "inactive" as `label-info` (blue) while
      `project/index.gsp` 64, `task/adminList.gsp` 24 and `layouts/digivol-projectSettings.gsp` 21 rendered the same
      status as `label-warning` (amber). Both now `badge--inactive`. This is exactly the drift semantic modifiers
      exist to prevent — with colour-named classes there was nothing to make the two agree.
    - `VolunteerTagLib` had a latent bug in the same block: `badgeClass` was initialised to the bare string `"label"`
      for the "Not yet validated" case, which rendered an unstyled tag. Now `badge badge--neutral`.
    - Dead code removed: `ProjectController.LABEL_COLOURS` (27), `catColourMap` (557), the `labelColourMap` model key
      at 540 and 721, and the `var labelColourMap = <cl:json …>` declaration at `project/editGeneralSettings.gsp`
      232. Committed separately — controller code, not styling.
    - **Correction to the 2026-09-25 decision entry.** That entry stated "**no GSP reads that model key**". Wrong —
      `project/editGeneralSettings.gsp` 232 declared a JS variable from it. The conclusion (dead) still holds,
      because the variable was never read: its only consumer was a commented-out
      `.addClass(labelColourMap[item.category])` three lines further down. But the evidence given was false, and it
      was false for the **fifth** time in this phase for the same reason — the grep that produced it combined five
      alternations and hit the 20-result cap, so the one GSP hit sorted below the cut. The deletion was only caught
      because a post-change grep for the symbol still returned a hit. Per-term greps, every time.
    - Also corrected: the same entry described the `.pill--*` migration as part of this task. It is not — see the
      new follow-up. The pill modifiers do double duty as filter-control state, and filter-nav is out of scope by
      decision, so migrating the tag half alone would duplicate every colour value.
    - Verified with `./gradlew compileGroovy` and `./gradlew assetCompile`, both clean; all 16 modifiers present in
      the compiled `digivol.css`; repo-wide greps for `label label-`, `label-<colour>`, `LABEL_COLOURS`,
      `catColourMap` and `labelColourMap` all return 0.
    - Mid-task error worth recording: an edit intended to delete the `LABEL_COLOURS` line instead replaced it with a
      duplicate `class ProjectController {` declaration. Caught immediately by reading the file back rather than by
      the compiler, which had not yet been run. Reading back after a structural edit is cheaper than the compile.
- 2026-09-25 — Phase 8 group 2 closed out: alerts, dropdown carets and the BS2 progress bar. **Group 2 is complete
  apart from the notebook-2 pill migration and the unreproduced double caret, both tracked as follow-ups.**
    - Badge radius reduced from the inherited `1em` pill to `0.5em` on review — the pill was the older style.
    - Alerts: `alert-block` (BS2, no CSS since BS4) removed from 5 sites. Two of those were `class="alert alert-block"`
      with **no variant at all** (`transcribe/_imageSelectWidget.gsp` 9, `transcribe/_cameratrapWidget.gsp` 9) — a
      bare `.alert` in BS5 has a transparent border and no background, so the "Warnings:" blocks on the transcribe
      widgets have been rendering as invisible boxes. Both now `alert-warning`. `picklist/wildcount.gsp` 50
      (flash message) took `alert-info`.
    - `project/_projectDetailsTable.gsp` 176 used `<tr class="alert">` — `.alert` is a block component, never a table
      row, and it contributed padding and a transparent border to a `<tr>`. Now `table-warning`, which is the BS5
      row variant and what the warning icon beside it always implied.
    - **Duplicate × found and fixed:** 5 `.btn-close` elements carried a literal `&times;`. Bootstrap 5 draws the ×
      as a background image, so every one of them rendered **two** × glyphs
      (`institutionAdmin/applications.gsp` 108, `institutionAdmin/index.gsp` 149, `picklist/manage.gsp` 107,
      `picklist/wildcount.gsp` 51, `transcribe/_imageSelectWidget.gsp` 10). This may be what the "double caret"
      report actually referred to — see the follow-up.
    - a11y in the same fix: four of those close buttons had `aria-hidden="true"` on a focusable control, and the
      fifth was an `<a href="#">` rather than a button. All now `<button type="button" … aria-label="Close">`. Same
      defect class as the modal `aria-hidden` issue fixed earlier the same day.
    - Dropdowns: 11 `<span class="caret">` removed. They were **invisible, not duplicated** — `.caret` has had no
      CSS since BS4 and none exists anywhere in the pipeline. The double caret was not reproduced; what was ruled
      out is recorded on the follow-up item so the next attempt doesn't repeat the search.
    - Progress bar: `picklist/wildcount.gsp` 62–65 converted from BS2 `.progress.progress-striped.active > .bar` to
      `.progress > .progress-bar.progress-bar-striped.progress-bar-animated`, and both JS handlers (now 128/133)
      retargeted. The CSV upload bar had no fill at all. Added `role="progressbar"`, `aria-valuemin/max/now` and an
      `aria-label`; the handlers now update `aria-valuenow` alongside the width, so the value is actually announced.
    - **Correction to the group 2 task list:** it named `picklist/wildcount.gsp` as *the* `.progress > .bar` site.
      There were two. `achievementDescription/_form.gsp` 89–93 had the same BS2 markup and was found only by a
      post-change verification grep, not by the audit. Its uploader was broken twice over: the BS2 classes have had
      no CSS since BS4, **and** the handler at 223 selected `$('#upload-progress bar')` — a bare *element* selector
      for a `<bar>` tag that does not exist, so it had never matched anything even when the CSS did work. Both
      fixed. Sixth instance this phase of a single-site claim that was really multi-site.
    - Verified with `./gradlew assetCompile` and `./gradlew compileGroovy`, both clean. Greps confirm 0 remaining
      `alert-block`, 0 `<span class="caret">`, 0 `&times;` inside `.btn-close`, 0 BS2 progress markup, and 1
      intentional bare `.alert` (the runtime-variant S3 placeholder).
- 2026-09-28 — Phase 8 group 3: `form-control` → `form-select` sweep completed, plus the `task/list.gsp` inline
  height. 42 files, 69 insertions / 69 deletions.
    - **67 sites, not the "~40+" the item estimated.** The old figure came from grepping single lines; `<g:select>`
      routinely wraps its attributes across three or four lines, so any count taken from a line-oriented grep
      undercounts. Every number in this entry comes from a parser that reads the whole tag body.
    - Same method corrected two other counts: there were **7** pre-existing `form-select` sites, not 4
      (`label/editCategory.gsp` 236 and `landingPageAdmin/_generalForm.gsp` 50 had been missed), and
      `project/_projectDetailsTable.gsp` has **3** live classless selects, not 5 — the other two (110, 119) are
      inside `%{-- --}%` comments. Final state: 74 `form-select`, 0 `form-control` on a select.
    - `.form-select` sizing was added to `modules/_forms.scss` 26–40 in a prior step, immediately after
      `.form-control`. The `-moz-padding-start` and `background-position` declarations are not padding-matching
      boilerplate — see the Forms conventions for why each is required.
    - **The four Tom Select targets were never in scope, contrary to the plan for this task.** `bvpSelect.init`
      (`assets/javascripts/bvp-select.js` 28) is the only `new TomSelect` call and resolves its targets by id;
      all four ids point at bare `<g:select>` with no class, so there was nothing to convert. Recorded in the
      conventions so the next sweep doesn't "fix" them.
    - Also confirmed: no code anywhere reads `data-live-search`. The attribute appears on four selects and is
      completely inert — residue from bootstrap-select, retired in Phase 7. Not removed in this task; it is dead
      markup, not a style defect.
    - `TranscribeTagLib` 305 converted. 273 and 342 are text inputs and stay `form-control`; **320 is a
      `radioGroup` carrying `form-control`**, which the conventions ban — new follow-up in group 3, to be fixed with
      the Phase 8a checkbox `cssClass` bug since both live in the same `switch`.
    - Deliberately not done: `project/_projectDetailsTable.gsp` (BS2 island — new follow-up with a prompt);
      `forum/index.gsp` 89, whose select is `nav-dropdown filter-nav__list-item` — filter-nav is out of scope by the
      2026-09-25 decision, and `form-select` would fight the notebook-2 styling.
    - Two process failures, both caught by verification rather than by the edit:
        - **Line endings.** `validationRule/edit.gsp` is the repo's one CRLF GSP. Editing it in text mode silently
          rewrote all 90 lines to LF — a one-token change presenting as a whole-file diff. Caught by
          `git diff --numstat` showing 90/90; reverted and re-applied at byte level. Check `--numstat` after any
          scripted edit: the diff *size* is the tell, not the diff content.
        - **Overlapping edits.** `transcribe/_latLongWidget.gsp` 6 contains `D°M'S\"` — an apostrophe inside a
          double-quoted attribute. A naive quote-tracker treats it as an opening quote and runs past the end of the
          tag; here it swallowed the select at line 35, so the outer replacement overwrote the inner one. **The
          script reported line 35 as converted when it was not.** Found by re-running the audit afterwards instead of
          trusting the sweep's own output. Related to the capped-grep lesson repeated five times this phase, but
          distinct: this was a tool reporting success for work it had undone.
    - Verified with `./gradlew compileGroovy` and `./gradlew compileGroovyPages` (both BUILD SUCCESSFUL), a re-run of
      the audit (0 remaining), and a pairwise diff check confirming all 67 changed line pairs differ **only** by
      `form-control` → `form-select` — i.e. none of the `<input>` elements sharing those files was touched.
    - Not verified: runtime appearance. The two Angular template-config pages (`wildlifeTemplateConfig.gsp` 232,
      `audioTemplateConfig.gsp` 217) and the JS-built select in `transcribe/_dynamicDatasetRows.gsp` 115 render at
      runtime, so compilation says nothing about them. The transcribe widgets are the ones to load first.
    - Corrected while in scope: stale line numbers on both `report/userReport.gsp` items (`input-sm` is 32/34/43, not
      69/71/80; the `input-group` + `col-*` sites are 31/39/49, not 68/76/86). The `.float-right` half of the BS3
      residue item is already resolved — that page's `<style>` block is now empty.
- 2026-09-28 — Phase 8 group 3: `has-error` → `is-invalid` + `invalid-feedback` completed. 65 fields across 10 views,
  one new taglib tag, one new spec. **Invalid fields now show feedback for the first time** — a bug fix, not a
  restyle.
    - **Not a rename — a relocation.** BS3's `has-error` was a `.form-group` wrapper class; Bootstrap 5 styles the
      *control* (`.form-control.is-invalid` etc.) and reveals the message via `.is-invalid ~ .invalid-feedback`, a
      general sibling selector. Each of the 65 fields therefore needed three coordinated edits — strip the wrapper
      class, add the interpolation to the control's own `class`, and insert the feedback block as a following
      sibling in the same parent. See the Forms conventions for the canonical shape.
    - **Decision taken (the item's open Prompt): server-side only.** There is no client-side constraint validation
      to integrate with. `validate[required]`, emitted by `TranscribeTagLib` 215 for mandatory fields, targets
      jQuery validationEngine — **which is not in this codebase**; separate greps for `validationEngine`,
      `jquery.validate` and `novalidate` all return 0. It has been inert markup for years. Recorded rather than
      removed: it is dead markup, not a style defect, and belongs with the Phase 8a `TranscribeTagLib` item.
    - New `<cl:fieldError bean field>` in `VolunteerTagLib`. Justified by 65 call sites, not speculative generality:
      the alternative was 65 copies of a four-line `<g:hasErrors><g:eachError>` block. It renders nothing when the
      bean is null or the field is clean, so it is safe on unpopulated create forms.
    - **Escaping is explicit and load-bearing.** The first implementation used `encodeAsHTML()`; the spec caught it
      passing `<script>` through unescaped. Cause: `grails.views.gsp.codecs.taglib` is `none` (`application.yml` 67)
      so taglib output is not auto-encoded, and `encodeAsHTML()` was a no-op on the codec-marked value returned by
      `g.message`. Switched to `HtmlUtils.htmlEscape`. This matters because a Grails validation message interpolates
      the **rejected value**, i.e. user input — so the naive version was a real, if narrow, injection path. The test
      was written before the fix, which is the only reason it was caught.
    - `VolunteerTagLibSpec` added: 6 AAA cases — renders the message, joins multiple errors with `<br/>`, renders
      nothing for a clean field / null bean / missing field attribute, and escapes markup. Full suite green.
    - **No CSS was written, deliberately.** Bootstrap's invalid-state rules out-specify our sizing overrides:
      `.form-select.is-invalid:not([multiple]):not([size])` is (0,4,0) and `.form-control.is-invalid` is (0,2,0),
      against (0,1,0) for our unqualified `.form-select` / `.form-control`. So Bootstrap's error-icon `padding-right`
      and the select's two-icon `background-position` win in the invalid state, while the `.form-select` padding
      added earlier in this phase still governs the normal state. Verified in the compiled `digivol.css`: 5
      `invalid-feedback` and 17 `is-invalid` rules present, including the reveal selector.
    - **Two more dead validation classes found, beyond the one the item named.** The item was written against
      `has-error`; enumerating the third argument of *every* `hasErrors()` call turned up `'errors'` (16 sites) and
      `'error'` (1). Neither has any CSS. The single `'error'` (`template/edit.gsp` 83) was a form-group in a file
      already being converted and was swept in, taking the total to 65. The 16 `'errors'` are the BS2 table-cell
      shape and are deferred to the `_projectDetailsTable.gsp` item. Lesson: the recurring failure in this phase has
      been a *capped* grep; this one was a grep for the wrong *term*. Enumerating the argument rather than searching
      for the expected value is what found them.
    - Bug fixed while in scope: `frontPage/edit.gsp` 104 checked `hasErrors(field: 'attributionText')`, but
      `FrontPage` has no such property — it is `heroImageAttribution` (domain 19). That check could never have
      fired. Rebound to the real property, so Hero Image Attribution can now show feedback.
    - Deliberately not done, each now a tracked follow-up: the duplication between the new field-level messages and
      the existing form-level summaries; `transcribe-validation.js`, the only remaining first-party `has-error`; the
      six bare checkboxes that took `is-invalid` without `form-check-input`; and the 16 `'errors'` table cells.
    - Two behaviour bugs found and **not** silently fixed, filed in Phase 8a: `user/edit.gsp` 81 renders the User Id
      field as `name="transcribedCount"` (duplicate id, orphaned label); and `LandingPageAdminController.save()`
      chains with model key `landingPage` while `_generalForm.gsp` reads `landingPageInstance` without safe
      navigation, so that form cannot currently re-render after a validation failure — which also blocks the new
      feedback on that one page.
    - Verified with `./gradlew compileGroovy`, `compileGroovyPages`, `assetCompile` and the full `test` task, all
      clean; a div-balance check on all 10 edited views; per-file `--numstat` proportionate to field counts (both
      13-field files are 39/26, i.e. 13 wrappers + 13 controls changed and 13 blocks added); and CRLF confirmed
      intact on `validationRule/edit.gsp`, which was the line-ending trap from the previous step.
    - Final counts: 0 `has-error` in GSPs/taglibs, 67 `is-invalid` interpolations (65 fields — `viewName` in
      `template/create` and `template/edit` emits it twice because of a `g:if`/`g:else` pair), 65 `<cl:fieldError>`.
- 2026-09-28 — Phase 8 group 3: required-field marking standardised on `.form-group.required`. 10 views, 26 required
  fields. **Also closes the "should required labels be bold?" open decision — no, asterisk only.**
    - Four mutually inconsistent mechanisms were in play. Only one had any CSS:
      `.form-group.required .form-label:after` (`modules/_forms.scss` 74-76), used at 6 sites. The other three were
      `.required-indicator` spans (5 sites, **no CSS at all** — they rendered only because the span contained a
      literal `*`), asterisks hard-coded into label text (17 sites), and the HTML `required` attribute on its own
      (34 sites, no visual marking). Everything now routes through the CSS mechanism.
    - **A live double-asterisk bug, exactly the one the item predicted as hypothetical.** The item warned that
      hard-coded asterisks "would double up if the class were added". In `achievementDescription/_form.gsp` that
      had already happened: `toggleFields` adds `.required` to `.grType` *and* un-hid a `required-indicator` span in
      the same label, so selecting the Groovy achievement type rendered **Code \*\***. Fixed by deleting the span,
      which is the same edit the standardisation required anyway.
    - **Asterisks that were lying, now corrected against the domain constraints rather than the markup:**
        - `NewsItem.isActive` and `LandingPage.enabled` are boolean checkboxes. `nullable: false` on a Boolean is
          satisfied by `false`, so neither is ever actually mandatory — asterisks removed. This also resolves a
          create/edit inconsistency: `newsItem/edit.gsp` already had no asterisk on `isActive` while
          `create.gsp` did.
        - `tutorials/create.gsp` and `edit.gsp` marked Institution required unconditionally, but only the
          `ifNotSiteAdmin` branch sets `required` and `Tutorial.institution` is `nullable: true`. The class is now
          emitted conditionally, matching the branch that enforces it. `<cl:ifNotSiteAdmin>` inside a class
          attribute follows existing precedent in `transcribe/_wildlifeSpotterWidget.gsp` 7/13.
        - `tutorials/create.gsp` file upload was `required` with **no** asterisk — the inverse error. Now marked.
        - `report/userReport.gsp` date range had an asterisk and no `required` on either input; both are pre-filled
          with defaults, so adding it is truthful and cannot fire in practice.
    - a11y: the item's Prompt asked to confirm the requirement is announced, since a CSS `:after` asterisk is not.
      Every one of the 26 is now backed by `required` or `aria-required` — verified by script, 0 unbacked. Two
      fields use `aria-required` rather than native `required` because they are TinyMCE-backed textareas, where a
      hidden invalid control makes the form unsubmittable; see the Forms conventions.
    - Deliberately not done, now tracked: the conditional `achievementDescription` groups still aren't announced
      (needs `aria-required` toggling in the legacy JS); the four spellings of the `required` attribute are left
      alone as cosmetic; `report/userReport.gsp` 30's `<label for="dateSelect">` points at a non-existent element.
    - Verified with `compileGroovy`, `compileGroovyPages` and the full `test` task, all clean; a script confirming
      all 26 `.required` groups contain a `.form-label` for the `::after` to attach to (0 missing) and that 0
      asterisks remain hard-coded in labels and 0 `required-indicator` references survive; per-file `--numstat`
      proportionate; CRLF intact.
    - No CSS was changed. The existing rule was already correct and already loaded; the work was making the markup
      agree with it.
- 2026-09-28 — Phase 8 group 3: `accept` attributes implemented from endpoint `allowedMimeTypes` (Step 6).
    - 15 native file inputs were updated (17 total in app; 2 already had `accept`).
    - Mapping landed for image, PDF and CSV uploads, including extension+MIME pairs for CSV and conditional
      `accept` on staging upload (image vs audio).
    - `achievementDescription/_form.gsp` was tightened from `image/*` to `image/jpeg,image/png` to match its
      controller allow-list.
    - `uploadTaskDataFile` MIME handling was aligned with staging CSV handling to avoid platform-dependent
      rejects where Windows reports `.csv` as `application/vnd.ms-excel`.
    - Security caveat remains open and intentionally separate from this styling task: `accept` is a picker filter,
      not enforcement. The unrestricted-upload follow-up in Phase 8a stays open.
    - Removed `project/_projectDetailsTable.gsp` and `picklist/edit.gsp` as unused dead code.
- 2026-09-28 — Phase 8 group 3: bare checkbox invalid-state styling fix completed.
    - Updated six checkbox controls to `form-check-input` so Bootstrap 5 draws the invalid state on the control, not
      only the adjacent feedback message.
    - Scope: `template/edit.gsp` (`supportMultipleTranscriptions`, `isGlobal`, `isHidden`),
      `landingPageAdmin/_generalForm.gsp` (`enabled`), `templateField/edit.gsp` (`mandatory`, `multiValue`).
    - Retired two dead BS3 `form-control-static` wrappers in `templateField/edit.gsp`.
    - In `template/edit.gsp`, removed the three checkbox-row `&nbsp;&nbsp;` separators inside the existing
      `padding-top: 10px` wrappers; wrapper/layout structure otherwise unchanged by decision.
- 2026-09-29 — Phase 8 group 3: required-attribute cleanup + conditional required-field announcement completed.
  - Standardised all `required` attributes to one shape: `required="required"`.
    Updated 20 controls that were previously `required=""`, `required="true"` or bare `required`; 14 controls
    were already in the canonical form.
  - Scope of the syntax cleanup: `achievementDescription/_form.gsp`, `label/editCategory.gsp`,
    `landingPageAdmin/_generalForm.gsp`, `institutionAdmin/_form.gsp`, `institutionMessage/_form.gsp`,
    `admin/manageInstitutionAdmins.gsp`, `admin/manageUserRoles.gsp`, `template/edit.gsp`,
    `template/create.gsp`, `user/listOptOut.gsp`, `user/addOptOutFragment.gsp`.
  - `achievementDescription/_form.gsp`: `toggleFields` now toggles `aria-required` on descendant
    `input, textarea, select` controls when `.esType` / `.agType` / `.grType` groups are shown/hidden, so the
    conditional requirement is announced without applying native `required` to hidden controls.
- 2026-09-29 — Phase 8 group 3: report-form BS3 residue + date-format validation follow-up completed.
  - `report/userReport.gsp` and `report/projectSummary.gsp`: removed `input-group` + `col-*` class mixing by moving
    grid classes to wrappers and updating `col-sm-offset-3` to `offset-sm-3`, while preserving current visual width.
  - `report/userReport.gsp`: removed dead BS3 `input-sm` classes and dropped the nested `col-md-9` from the select
    inside the `col-md-8` wrapper.
  - `newsItem/create.gsp` and `edit.gsp`: `dateExpiresPicker` now has visible format guidance (`Format: dd/MM/yyyy`),
    a `pattern` for early client feedback, and field-level invalid display via `is-invalid` + `<cl:fieldError>`.
  - `NewsItemController.save()` / `update()`: invalid `dateExpiresPicker` values no longer throw parse exceptions;
    they now reject `dateExpires` with a field error and re-render the form with datepicker range defaults.
- 2026-09-30 - Phase 8 group 3: `TranscribeTagLib` radio + checkbox class alignment completed.
  - `FieldType.radio`: replaced `form-control` with `form-check-input` and changed option wrappers from
    `radio-item` spans to Bootstrap 5 `form-check` + `form-check-label` markup.
  - Restored `cssClass` propagation on both radio and checkbox branches so mandatory-field classes are not dropped.
  - Added focused spec coverage in `src/test/groovy/au/org/ala/volunteer/TranscribeTagLibSpec.groovy`.
  - Follow-up added to Phase 9: decide and execute retirement of legacy `validate[required]` emission.
- 2026-09-30 - Phase 8 group 4: Fixed navbar and condensedNav for multiple display dimensions.
  - Add breadcrumb label wrappers for all crumbs with hover titles in `VolunteerTagLib`.
  - Implement CSS-driven long-label truncation structure (middle-ellipsis rendering) in nav styles.
  - Improve breadcrumb vertical centering in section layout styles.
  - Align condensed nav top/row behavior and left-right balancing hooks.
  - Remove .digivol-logo font-size rule and enforce white navbar background.
  - Apply footer logo style-only fix to match navbar image rendering pattern.
  - Remove condensed-nav white background only.
  - Keep condensed-nav content aligned to the centered main container width.
  - Left-align the back button and tab within their respective columns.
  - Remove top gap above the condensed tab.
  - Updated action buttons on project index page for mobile displays
- 2026-09-30 - Phase 8 group 5: Project index page with info cards completed.
- 2026-10-01 - Institution list cards now use shared stat-card metrics; institution index/list responsive breakpoints were aligned to lg.
  - Institution home page has updated progress bar and stat cards. Project cards updated with stat info cards and responsive breakpoints aligned to lg.
  - Project list and customLandingPage list now has updated stat cards and responsive breakpoints aligned to lg.
  - Project home page updated with responsive breakpoints aligned to lg.
  - Home page updated with stat info cards and responsive breakpoints aligned to lg.
  - Fixed navbar in responsive breakpoints.
  - Updated `project/index.gsp` expedition team members for BS5 card layout.
- 2026-10-02 - Updated dropdown menu styles to BS5
  - Fixed bug on Audio and Wildlife spotter templates where clear filter link was not working correctly.
  - Fixed issue with EmailService where emails were being sent too fast (some servers have anti spam measures)
- 2026-10-03 - Stats/Honourboard/Contribution Widgets
  - Refactored stats/honourboard/contribution widgets to use BS5 card layout.
  - Expanded stats widget to include more stats and updated the layout.
    - Added new stats for total transcriptions, projects, institutions, species transcribed, average time to transcribe
    - New index added to Field table to improve efficiency with stats queries.
- 2026-10-13 - Updated `stats/index.gsp`, updated tabs to BS5, removing the Angular UI tabs and replaced with BS5 tabs. 
- 2026-10-14 - Fixed accordion on `template/edit.gsp`, updated to BS5 accordion.
- 2026-10-15 - Custom landing page admin
  - Cleaned up index page (removed edit button, changed link text size)
  - added accordion to table row for more details (description, tags and image)
  - added confirmation on delete button where there was none before
  - Updated edit icons to fa-pencil for consistency
  - Updated all FA icons to a set width
  - Updated action buttons on user/adminList to same style as others (btn-outline-secondary)
- 2026-10-16 - Updated `wildlifeTemplateConfig.gsp` to BS5 card layout, with updated button and thumbnail styles.
- 2026-10-19 - Updated `audioTemplateConfig.gsp` to BS5 card layout, with updated button and thumbnail styles.
  - Updated questionnaire template to BS5 (carousel, buttons, layout)
- 2026-10-20 - Updated calls to bvp.alert to remove any titles or headings.
  - Updated large lists to condensed div with overflow on `labels/editCategory`, `adminStats/index (download tab)`, and `leaderboardAdmin/index`.
  - Updated layout of `topList` (top 20 volunteers)
  - Updated action buttons on `label/editCategory`
  - Updated edit pages to remove edit buttons and make main column the edit link.
- 2026-10-21 — Phase 8 task 6: Keyboard inaccessible buttons/a11y completed.
  - `fieldHelp` controls in `TranscribeTagLib` and `VolunteerTagLib` now emit semantic `<button type="button" class="fieldHelp">` triggers (replacing non-focusable anchor usage).
  - Updated explicit tooltip bind selectors from `a.fieldHelp` to `.fieldHelp` in `template/manageFields.gsp`, `task/staging.gsp`, and `transcribe/_dynamicDatasetRows.gsp`.
  - Updated shared field-help styling in `assets/scss/modules/_components.scss` to support button rendering (`border: 0`, `background: transparent`) without visual regressions.
  - Replaced `.ct-well .btn:focus { outline: none }` patterns with keyboard-visible `:focus-visible` rules in `audiotranscribe.css`, `wildlifespotter.css`, and `cameratrap.css`.
- 2026-10-21 — Phase 8 task 6: upload progress/status announcements completed.
  - Added live-region semantics to `achievementDescription/_form.gsp` `#upload-progress`.
  - Added explicit badge upload status announcements (start, complete, failed) in
    `achievementDescription/_form.gsp`.
  - Removed `task/selectImagesForStagingFragment.gsp` as it is no longer reachable or needed.
- 2026-10-21 — Phase 8 task 6: landing page image upload now requires explicit submit.
  - Replaced `#heroImage` auto-submit-on-change in `landingPageAdmin/editImage.gsp` with an explicit `Upload` button
    (`btn-secondary`) and retained the existing Reset flow.
  - Added a minimal flash message region with `role="status"` + `aria-live="polite"` so upload status is announced.
  - `LandingPageAdminController.uploadImage` now only uploads when `save-hero` is submitted, and reports
    uploaded/removed/no-file outcomes via flash messages.
  - Added controller tests for clear, upload, and no-file branches.
  - Commit message: `Phase 8 task 6: require explicit landing page image upload action`
- 2026-10-21 — Phase 8 task 6: duplicate paginator names now distinct.
  - Applied `ariaLabel` at duplicated paginator call sites in `forum/index.gsp` (`Topics, top` / `Topics, bottom`)
    and `user/show.gsp` (`Tasks, top` / `Tasks, bottom`).
  - Added `PaginationTagLibSpec` coverage to verify custom `ariaLabel` output on the wrapping `<nav>`.
  - Commit message: `Phase 8 task 6: label duplicated paginators for a11y`
- 2026-10-22 - Redesigned user notebook for BS5, with updated buttons, cards and layout.
  - Optimised `getNotebookTaskList()` query and count performance
- 2026-10-23 - Cleaned up old/unused Styles for notebook/forum
  - Added thumbnail to notebook task history table. Also added functionality to open image in a modal.
- 2026-10-27 - Refactored forum UI to Bootstrap card-based layout across topic list/view/edit/new-topic pages.
  - Added forum moderator actions for topic state: mark answered/unanswered and lock/unlock.
  - Updated forum watch behavior (topic + expedition context) and related button states.
  - Added quoted-reply handling path in preview/edit flows, including quote detection.
  - Extended watched expeditions sorting support (sort/order) in forum service/controller.
  - Updated shared URL builder in bvp-common.js and migrated callers (leaderBoard, newsItem, project).
  - Added forum SCSS updates (badges, borders, forms/TomSelect, blockquotes, avatar sizing); removed legacy forum CSS block from digivol-custom.css.
  - Added/updated forum backup GSP snapshots and added new specs: ForumControllerSpec, ForumTagLibSpec.
- 2026-10-29 - Refreshed task admin thumbnail grid in `grails-app/views/task/_taskListThumbs.gsp` with clearer status badges/progress and action buttons (transcribe/resume/validate/view), improving scanability for high-volume task management.
  - Added transcription-count awareness to task listings via `grails-app/services/au/org/ala/volunteer/TaskService.groovy` and `grails-app/services/au/org/ala/volunteer/FieldService.groovy`, including grouped SQL and non-null transcription joins.
  - Introduced transient numberOfTranscriptions on `grails-app/domain/au/org/ala/volunteer/Task.groovy` so list screens can show progress without schema changes.
  - Hardened showDetails query handling in `grails-app/controllers/au/org/ala/volunteer/TaskController.groovy` (sortable whitelist, bounded max, default sort/order) to keep field browsing controlled and predictable.
  - Reworked `grails-app/views/task/showDetails.gsp` into structured metadata + grouped transcription field sections, with collapsible transcriber/activity panels and optional system metadata visibility.
  - Extended `grails-app/taglib/au/org/ala/volunteer/VolunteerTagLib.groovy` with richer transcriber output, new activity log rendering, reusable return-to-top control, and more flexible thumbnail rendering options.
  - Updated `grails-app/views/task/adminList.gsp` search URL handling to preserve filter/sort/paging context when searching.
  - Added fixed-header anchor support (`grails-app/views/layouts/digivol-main.gsp`) and smooth scroll targeting from summary metadata to transcription groups in `grails-app/views/task/showDetails.gsp`.
  - Cleaned carousel structure in `grails-app/views/transcribe/templateViews/questionnaireTranscribe.gsp` and added unit tests for showDetails defaults/capping/grouping in `src/test/groovy/au/org/ala/volunteer/TaskControllerSpec.groovy`.
  - Added supporting UI styling in `grails-app/assets/scss/layouts/_colours.scss`, `grails-app/assets/scss/modules/_buttons.scss`, and `grails-app/assets/scss/modules/_components.scss`.
- 2026-10-30 - Updated grails-app/views/tutorials/index.gsp to BS5 card layout, with updated button and thumbnail styles.
  - Updated tutorial list to display in a modal instead of separate page.
  - Added auto generated description for tutorials without a description.
- 2026-11-03 - Migrated News Items index/show/create/edit pages to Bootstrap 5, with a single featured latest item on the index.
  - Added an image caption field to news items (DB migration, validation, tag stripping for XSS safety).
  - Added editor help text explaining that the first 2 paragraphs are used as lead text.
  - Added sortable author column and `updatedBy` tracking on news item edits and image removal.
  - Built a reusable alert taglib, partial and SCSS for domain/system alerts.
  - Updated the BS5 migration plan
- 2026-11-04 - Phase 8 group 7 "Standardise table styles" completed.
  - Scoped notebook table/card styling to its two table components, replaced 15 Bootstrap 3 `table-condensed` uses with
    Bootstrap 5 `table-sm`, and aligned the remaining data/summary tables with the documented `.table` convention.
  - `./gradlew assetCompile --offline` and `./gradlew compileGroovyPages --offline` passed.
  - Follow-ups: responsive notebook table headers are still hidden with `display: none`; `forum-2.scss` and
    `_forum.scss` appear unreferenced, and table-only rules in `forum.css` need a runtime-markup check.
  - Removed the whole `notebook-2` SCSS overlay (6 files, about 1,490 lines). The `news.scss`, `tutorials-2.scss` and `notebook-reset.css` links in the news and tutorial views went with it.
  - Moved the `.custom-search-input` component CSS from `_nav.scss` to its documented home, `modules/_search.scss`. Dropped two redundant `!important`s.
  - Closed these Phase 8 group 7 cleanup items in the BS5 plan:
    - dead forum-2 styles
    - the `forum.css` table audit
    - the search CSS move and its `!important` check
    - the `.card-filter` margin check
    - the bare element selector audit
    - Tidied the forum markdown help page and the tutorials modal.
  - Removed `digivol-custom.css`, the last post-SCSS override stylesheet. `digivol.css` now loads `main` with no later custom file.
  - Moved the rules still in use into `modules/_components.scss`. Tokenised the font sizes to the `$font-size-*` scale. Covered `.tag`, `.currentFilter`, sortable table headers, `.admin` page tweaks and the stats/map helpers.
  - Deleted dead selectors, including the commented-out `.admin h1` and the unused nav/subheading rules.
  - Added `.projectActionLinks` to `_buttons.scss`.
  - Closed the `digivol-custom.css` font-size review item in the BS5 migration plan.
  - Renamed the eyebrow styles, previously `h2.heading`, `.pre-header` and `.body-heading`, to `.eyebrow` and `.eyebrow--body`. Renamed the mixin to match and updated about, home, institution, project and leaderboard-admin views.
  - Resolved `page.primaryColour` once in `_commonCss.gsp` and reused it for the `theme-color` meta tag and `--brand-primary`.
  - Deleted the legacy CSS and SCSS entry points left over from the notebook-2 removal, plus the unused `forum.css`, `jquery-ui.css`, `institution-dropdown.css` and `digivol-expedition.css`.
  - Added `.css` extensions to asset links in the layouts and linked `typeahead.css`.
  - Updated the BS5 plan: eyebrow convention rewritten, two Phase 8 items closed.
- 2026-11-05 - Phase 8 group 5 datepicker popup styling completed.
  - Added scoped calendar styling and Font Awesome chevrons in `admin-stats.css`; no widget markup or vendor files changed.
  - Confirmed the active Statistics page uses the datepicker only; no `uib-timepicker` usage was found.
- 2026-11-09 - Added a `reorderFields` endpoint to `TemplateController`. It checks permissions and input and returns a
  409 if the template changed under the user. It has new Spock coverage in `TemplateControllerSpec`.
  - Rebuilt the template field manager (`template/manageFields`) with drag-and-drop ordering. Migrated the field edit
    and add-field views to BS5.
  - Migrated the Wildlife Spotter transcribe view and its JS to the Bootstrap 5 Carousel and Tooltip APIs. Added tooltip
    disposal and a shared comment-toggle helper.
  - Updated task list and admin list tables. Transcribers now show in a dropdown badge.
  - Replaced the project admin stats table with stat cards. Moved their SCSS out of the nested block.
  - Added xl-breakpoint utilities, `fw-mono` and `lh-xl`, and fixed some z-index and position values in the audio and
    wildlife CSS.
  - Added success/error labels and changed "Image ID" to "Image Name".
  - To do: run the Spock tests and clean out commented-out code.
  - Updated condensed nav to a more modern layout with BS5 classes.
- 2026-11-10 - Added tutorial sort functionality.
  - Continued the BS5 admin table cleanup across about 15 admin views:
    - institution admin
    - institution messages
    - labels
    - news manage
    - tutorials manage
    - templates
    - users
    - settings
    - project manage
    - manage uploads
  - Standardised row actions to right-aligned columns with `btn-group btn-light border` buttons. Replaced the "Action" header text with hidden headers.
  - Converted the task errors list to a collapsible Bootstrap accordion.
  - Settings table: monospace setting keys, long values truncated to 500px, edit button restyled. Restyled test email form.
  - Added `$font-size-2xs` and an `.fs-9` utility.
- 2026-11-11 - Updated institution contact panel to a BS5 card that shifts with responsive breakpoints.
- 2026-12-01 - Built the System Activity admin dashboard: live users, active vs idle counts, open event-source requests, longest session, and 15-minute rate of change.
  - Added `ActivityMonitorService` with rolling 60-minute snapshots, with Spock specs.
  - Added the `<web:badge>` taglib so badges are rendered consistently, and moved the existing views to it.
  - Improved expedition management: sort by task count, S3 and data-file indicators, a JSON project search, and removal of featured images.
  - Added a 512 KB limit on banner uploads, and improved image metadata handling.
  - Migrated about 120 views to Bootstrap 5, covering forms, labels, layouts, and typeahead styling.
  - Updated the Bootstrap 5 migration docs.
- 2026-12-03 - Finished the Bootstrap 5 migration of the transcribe pages. This covers all 14 task templates, the date, lat/long, range, sheet number and collector widgets, and the dynamic dataset rows.
  - Rewrote the dynamic dataset rows. Select and radio options now come from the project picklist on the server. The JS-rendered markup is HTML-escaped, with responsive columns per field type, field help buttons and inline CSS removed.
  - Decided how validation works in transcribe-validation.js:
  - Errors now put is-invalid on the input control instead of has-error on the wrapper.
  - Warnings stay alert-only.
  - Date validation messages are now typed as Error.
  - Legacy has-error and has-warning classes are cleared.
  - Hidden inputs fall back to a visible sibling.
  - Made the date widget's "(from)" and "(to)" real <label>s for accessibility.
  - TranscribeTagLib got responsive columns, gutters and spacing. Zero or negative column counts are now rejected.
  - VolunteerTagLib: the divider takes a size attribute, customClass appends instead of overwriting, and there is a new customStyle attribute.
  - Cleaned digivol-task.gsp and fixed loadProgress.gsp. Added .insert-symbol-button and raised the image viewer height to 500px.
  - Ticked off the transcribe items in the migration plan, added a tutorials TODO and a 2026-12-03 log entry.
- 2026-12-04 - Fixed the unrestricted file upload issue on the admin endpoints:
    - The default FileUploadService.uploadFile now saves under a hash-based name, so an attacker-controlled filename (e.g. ../../x) can't be used.
    - The file extension now comes from the content type, with bin as the fallback, and audio types were added.
    - The 255-char limit now checks the sanitised original filename.
  - Added content-type allow-lists, plus empty-file checks, to the upload actions that lacked them:
    - FrontPage hero and logos
    - LandingPage hero
    - Picklist CSV
    - Template CSV
    - Template spotter files
  - Reworked the landing page create.gsp into a BS5 card with an error alert. "Remove Image" now only shows when there's an image to remove.
  - Tests:
    - New FileUploadServiceSpec.
    - Extended the LandingPageAdmin, Picklist and Template controller specs.
    - Updated TranscribeTagLibSpec for the mt-2 class change.
  - Ticked off the upload item in doc/bootstrap5-migration-plan.md.
  - Fixed the landing page validation re-render. Failed saves now chain with the landingPageInstance key, and create() and edit() read it, falling back to the old landingPage key. The same change covers saveProjectLabels().
  - manageUserRoles.gsp: the institution/project radio toggle now moves the required attribute to whichever select is visible.
  - Tutorial links from the expedition page and task nav now open tutorials/index?institutionId=…, and the tutorials page auto-opens that institution's modal.
  - project/manage.gsp: added a "No Tutorial" badge and a new Archived icon.
  - Adjusted the badge and orange palette colours, and turned off the typeahead hint in label-autocomplete.js.
  - singleSectionTranscribe.gsp: replaced the table header with a BS5 list-group and removed the tutorialLinks column.
  - Commented out the "Mapping tool" button in observationWithGeoTranscribe.gsp.
  - Ticked off the three items in the migration plan.
- 2026-12-05 - rework picklist manage and archive guards
  - Picklists
    - Rebuilt picklist/manage in Bootstrap 5.
    - The collection-code dropdown now includes a "Global (no collection code)" option and filters the picklist dropdown.
    - Added inline picklist creation, a "Modified" badge with Revert, and grouped Upload, Download, Sort and Reverse actions.
    - Three new endpoints: picklistsForInstitution, picklistCsv and ajaxCreatePicklist. The last one checks the field name against DarwinCoreField and rejects duplicates.
    - download redirects with a message when the picklist is missing.
    - Extended PicklistControllerSpec.
  - Archived projects
    - TranscribeController and ValidateController now redirect archived projects to the project page with a message. This closes the server-side gap I flagged yesterday.
    - Task lists show "View Data" only, showDetails actions are disabled, and the project page shows "Expedition archived".
  - Templates
    - Disabled the cameratrap, specimenLabel and genericLabels views for create, change, clone and project assignment.
    - Template list now sorts by name.
    - template/create is now a BS5 card with an error alert.
    - Fixed the manageFields move-to-position off-by-one.
    - Wildlife config tooltips are now disposed and re-created on minimise, maximise and remove.
  - Smaller fixes
    - task/list uses bvp.getNewLink().
    - admin/tools buttons got type="button".
    - Removed double-encoding in the collection event search.
    - Project label autocomplete shows the category name.
  - Ticked off about ten items in the migration plan.
- 2026-12-06 - standardise admin list tables and badges
  - Brought about 30 admin list pages onto one table style: unstriped rows, a light header with small uppercase labels, and smaller body text. This covers achievements, users, roles, institutions, messages, labels, landing pages, leaderboard, news, picklists, reports, settings, tasks, templates, tutorials and validation rules.
  - Replaced the "N things found." text with a count badge on the list pages.
  - Replaced status icons with labelled badges:
    - Active, Inactive and Expired on news items.
    - Linked and Not Linked on tutorials.
    - Global and Hidden on templates.
    - Inactive on institutions.
    - Enabled and Inactive on landing pages.
  - Added .badge--expired, .badge--global and .badge--tutorial-linked styles.
  - Institution messages now list their recipient expeditions in a dropdown instead of a hover tooltip.
  - Smaller changes:
    - Monospace column for regexes in validation rules.
    - Help text on newsItem/create and tutorials/edit.
    - Entity-name fix in user/listOptOut.
    - Button and badge tweaks in user/edit, _condensedNav and the forum list.
  - Views and styling only, with no controller changes.
  - show global errors only and keep form state on failure
    - Resolved the duplicate error messages on admin forms. The new <cl:globalErrors> tag shows only object-level errors in the alert, HTML-escaped, and field errors now appear only beside their controls. It's applied to about 13 forms.
    - Made failed saves and stale edits keep their data:
      - Template, TemplateField and User share an editModel() helper, so re-rendering the edit page keeps its dropdowns and lists.
      - Optimistic-lock failures now show as global errors.
      - Institution errors return to the apply, create or edit form.
      - LandingPageAdmin keeps the chained instance and its errors.
      - ValidationRule re-renders on failure.
      - The create-template and create-picklist pages keep what was entered.
    - FrontPage: the system message and attribution length checks are now field errors on the edit page, and numberOfContributors is bound so 0 is kept.
    - Tests: three new controller specs (FrontPage, User, ValidationRule) and extra cases in the LandingPageAdmin, Template, TemplateField, InstitutionAdmin and VolunteerTagLib specs. I haven't seen results, since you run them manually.
    - Ticked off the error-summary item in the migration plan.
  - migrate Font Awesome 4 icons to Bootstrap Icons
    - Replaced Font Awesome 4.7 with Bootstrap Icons 1.13.2 across the whole app. That's about 110 files: GSP views, ForumTagLib, TranscribeTagLib, VolunteerTagLib, the notification and audio JS, and the SCSS and CSS.
    - Vendored Bootstrap Icons with its licence and deleted the old Font Awesome vendor directory. A final search found no remaining fa fa- or font-awesome references.
    - Added .icon-* helper classes for size, fixed width and spin, to replace fa-lg, fa-2x, fa-fw and fa-spin. The accordion chevrons and admin-stats arrows now use Bootstrap Icons glyph codes.
    - Accessibility: decorative icons are aria-hidden, and icon-only links and buttons got aria-labels. That includes search, news, social links, audio play/pause and forum actions.
    - Wrote doc/bootstrap-icons-migration.md listing icons that were swapped for the closest match, such as fa-spinner → bi-arrow-repeat and fa-clone → bi-copy.
    - Tests: new spinner spec, and WebUtilTagLibSpec markup updated.