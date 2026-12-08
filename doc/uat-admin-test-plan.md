# UAT Plan 2: Admin / System-Expert Testers

**Scope:** DG-255 (Bootstrap 3 → 5 migration plus related functional changes). Compares merge-base `4bd63b62` (6.3.1-SNAPSHOT) with branch `feature/dg-255-bootstrap5` (6.3.2-SNAPSHOT).
**Roles needed:** Site Admin (ROLE_ADMIN), Institution Admin (for at least two institutions, plus one institution you don't administer), Validator, and a standard volunteer for negative checks.
**Environment:** a copy of production data is ideal, because several changes depend on data volume.

## Watch-Outs / Known Risk Areas
- **Removed pages and endpoints:** project wizard (`project/wizard*`), `user/list`, `user/show` (old), `user/editRoles`, `user/deleteRoles`, `user/achievements`, task `summary`/`edit`, forum `editTopic`/`postMessage`, `getInvolved`, `admin/tutorialManagement`. Check nothing still links to them.
- **Permissions:** tutorial actions, picklist/template/institution uploads and the admin dashboard now enforce role and institution checks. Test as Institution Admin and as a volunteer, not only as Site Admin.
- **File uploads (security fix):** hash-based saved file names; content-type allow-lists on front page, landing page, picklist and template uploads.
- **Domain constraints:** `Project.template`, `Project.institution`, `Project.projectType` are now **non-nullable**. Existing data and create/clone flows may fail validation.
- **Form error handling:** failed saves now keep the form state and show field-level errors, with only object-level errors in the top alert (`<cl:globalErrors>`). Optimistic-lock conflicts show as a global error.
- **Bootstrap 5 hot spots:** modals (`data-bs-*`), tabs and collapse on stats and project settings, dropdown menus, tooltips (native BS5 replaced qTip), datepicker, colour picker, switches and selects (bootstrap-select and bootstrap-switch removed), and Sitemesh layouts (`digivol-main`, `-task`, `-projectSettings`, `-institutionSettings`, `-achievementSettings`, `-reporting`, `-landingPage`).
- **Database:** 3 new Flyway migrations (two indexes on `field`, new `stats_session_filter` table, `news_item.image_caption`).
- **Performance:** notebook task list query rewritten, stats service reworked (`VolunteerStatsService`), picklist and template lists.
- **Disabled template views:** `cameratrapTranscribe`, `specimenLabelTranscribe`, `genericLabelsTranscribe` and `audioTranscribe` are in `Template.DISABLED_VIEWS`.

## How to use this plan
- Mark each test Pass / Fail and file a bug from the template at the end.
- **Type:** **Functional** or **UX** (UX covers BS5 layout and behaviour).

---

## A. Dashboard and system tools

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **ADM-01** Admin dashboard (`admin`: index) | Functional | Site Admin | 1. Open the admin index. 2. Wait for all tiles to load. 3. Compare each number to the data (institutions, users, templates, custom landing pages, achievements, news, active projects). | Each tile shows a number. Counts match the database. Archived and inactive projects are excluded from **Active projects**. |
| **ADM-02** Dashboard scoping | Functional | Institution Admin | 1. Open the admin index. 2. Read the institutions, templates and active project counts. | Counts only include your institutions, and no site-wide tile (such as landing pages) leaks anything restricted. |
| **ADM-03** Dashboard data endpoint (`admin`: getAdminInfoByKey) | Functional | Volunteer, then Admin | 1. As a volunteer, request `/admin/getAdminInfoByKey?key=userCount`. 2. As admin, use an invalid key. | Volunteer gets **403** JSON. Invalid key returns **400** "Invalid key". |
| **ADM-04** Dashboard layout | UX | Site Admin | 1. Open the admin index at desktop, tablet and phone widths. | Tiles wrap neatly, white admin background, no overlap. Links go to the right pages. |
| **ADM-05** System activity monitor (`admin`: systemActivity) | Functional | Site Admin | 1. Open **System Activity**. 2. Leave it open for a minute. 3. Open the user activity detail. | Page loads, data refreshes, and user activity shows. Non-admins can't open it. |
| **ADM-06** Admin tools / current users / mailing list | UX | Site Admin | 1. Open `admin/tools`, `currentUsers`, `mailingList`. | Tables render with the standard style. Buttons work. |
| **ADM-07** Mapping tool and migrate projects | UX | Site Admin | 1. Open `mappingTool` and `migrateProjectsToInstitutions`. | Pages render. Dropdowns and buttons work. |

## B. Users, roles and institutions

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **ADM-08** User admin list (`user`: adminList) | Functional | Site Admin | 1. Open the user admin list. 2. Search, sort and paginate. 3. Open a user. | Search, sort and paging work. Row actions use the new table and badge style. |
| **ADM-09** Manage user roles (`admin`: manageUserRoles) | Functional | Site Admin | 1. Open **Manage User Roles**. 2. Add a role to a user with the toggle on and off. 3. Submit with the required fields empty. | The required attribute switches correctly. Validation shows on the right fields. Role is saved. |
| **ADM-10** Removed role pages | Functional | Site Admin | 1. Visit `/user/editRoles`, `/user/deleteRoles`, `/user/list`, `/user/achievements`. | Clean 404 or redirect. No stack trace, and no menu link points to them. |
| **ADM-11** Edit a user (`user`: edit/update) | Functional | Site Admin | 1. Edit a user. 2. Save a bad value. 3. Open the same user in two tabs, save in one, then save in the other. | Field-level error beside the box. Stale save shows an optimistic-lock error as a global error. Entered data is retained. |
| **ADM-12** Add user label (`user`: addUserLabel) | Functional | Site Admin | 1. Add a label to a user. | Label is added and the page updates. |
| **ADM-13** Delete user | Functional | Site Admin | 1. Delete a test user. | Confirmation pop-up appears, and the delete works. |
| **ADM-14** Institution admins (`admin`: manageInstitutionAdmins) | Functional | Site Admin | 1. Add and remove an institution admin. | Changes are saved. |
| **ADM-15** Institution list and view (`institution`) | UX | Any | 1. Open the list, search and paginate. 2. Open an institution. | Filters and totals are correct. Contact panel looks right. |
| **ADM-16** Institution settings and logo (`institutionAdmin`: logo) | Functional | Institution Admin | 1. Open institution settings. 2. Upload a JPEG/PNG logo. 3. Upload an invalid file (PDF/EXE renamed to PNG). 4. Reload the logo URL. | Valid image is saved and displays. Invalid file is rejected with a clear message. Saved file name is hash-based, not the original. |
| **ADM-17** Institution messages (`institutionMessage`) | Functional | Institution Admin | 1. Open the institution messages list. 2. Compose a message and choose recipients from the dropdown. 3. Approve a message (Site Admin). | Recipient dropdown works and the status badges are correct. List uses the new table style. |

## C. Expeditions (projects)

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **ADM-18** Create expedition (`project`: create/save) | Functional | Institution Admin | 1. Click **Create**. 2. Submit with template, institution or type empty. 3. Complete and save. | Required fields (**template, institution, project type**) are enforced with field-level errors. Valid save works. |
| **ADM-19** Old wizard removed | Functional | Site Admin | 1. Look for any links to the project wizard. 2. Open `/project/wizard`. | No link remains. Direct URL returns a clean not-found. |
| **ADM-20** Existing expeditions with missing links | Functional | Prod-copy data | 1. Open and edit expeditions that have no template, institution or project type (if any exist). | Page opens and the save asks for the missing values, with no stack trace. |
| **ADM-21** Expedition settings tabs (`project`: edit, editGeneralSettings, editPicklistSettings, editMapSettings, editTaskSettings, editTutorialLinksSettings, banner/background image) | UX | Institution Admin | 1. Open each settings page in the `digivol-projectSettings` layout. 2. Change a value and save. | The side navigation highlights the current page. Saves persist and success alerts show. |
| **ADM-22** Tutorial link settings | Functional | Institution Admin | 1. Add and remove tutorials on an expedition (`updateTutorialsInProject`). | Selection is stored and displayed on the expedition. |
| **ADM-23** Images and uploads (`uploadFeaturedImage`, `uploadBackgroundImage`, `removeFeaturedImage`) | Functional | Institution Admin | 1. Upload a valid image. 2. Upload a wrong file type. 3. Remove the featured and background images. | Valid is saved. Invalid rejected. Removal works. Featured image uses the cropped, cover display. |
| **ADM-24** Expedition manage list (`project`: manage) | Functional | Site and Institution Admin | 1. Open **Manage**. 2. Sort by each column, filter, and paginate. | Sorting is correct and stable (`ProjectManagementSort`). Institution Admins only see their institutions. |
| **ADM-25** Archive and inactive toggle (`archive`, `toggleProjectInactivity`) | Functional | Site/Institution Admin | 1. Archive a test expedition. 2. Toggle active/inactive. 3. As a volunteer, open it for transcribe and validate. | Archive and toggle succeed. Transcribe and validate redirect to the project page. Task list only shows **View Data**. |
| **ADM-26** Clone, delete tasks, delete project | Functional | Site Admin | 1. Open each fragment (`cloneProjectFragment`, `deleteAllTasksFragment`, `deleteProjectFragment`). 2. Complete each on a test project. | Modals open and close. Confirmation is required, and actions run correctly. |
| **ADM-27** Labels (`addLabel`, `removeLabel`, `newLabels`) | Functional | Admin | 1. Add an existing label, create a new label, remove a label. | Labels update on the project. The label category text shows in brackets. |
| **ADM-28** Exports and downloads (`exportCSV`, `mailingList`, `downloadImageArchive`) | Functional | Admin | 1. Export CSV. 2. Open the mailing list. 3. Download the image archive. | Files download and contain the expected data. |
| **ADM-29** Expedition progress and resets (`loadProgress`, `resetProjectSize`, `summary`) | Functional | Admin | 1. Open the project summary. 2. Reset the project size. | Progress and counts are accurate. |
| **ADM-30** Custom landing page (`customLandingPage`) | UX | Admin | 1. Open a project's custom landing page. | Uses the `digivol-landingPage` layout, and it displays correctly. |
| **ADM-31** Expedition staging data (`stagingService`) | Functional | Admin | 1. Open a project with a staging profile or data file. | Data file link and staging info display. |

## D. Tasks and transcription templates

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **ADM-32** Task details (`task`: show) | Functional | Admin / Validator | 1. Open a task's detail page. | Transcriptions by each transcriber and the viewed-by history display. The old `task/summary` and `task/edit` pages are gone. |
| **ADM-33** Task list for admins (`task`: list/admin menu) | UX | Admin | 1. Open the task list. 2. Open the admin menu on a task. | Admin menu works. Table is in the standard style. |
| **ADM-34** Template list (`template`: list) | Functional | Site Admin and Institution Admin | 1. Open the template list. 2. Filter by institution and status. 3. Find templates not used in any project. | Templates sort by name. An **Unassigned** badge shows on templates without projects. With an institution filter and no status, the user's own unassigned templates also appear. |
| **ADM-35** Template list scoping | Functional | Institution Admin | 1. Open the template list. | Only your institutions' templates (and your own unassigned ones) appear. |
| **ADM-36** Create and edit template (`template`: create/edit) | Functional | Admin | 1. Create a template with a missing name. 2. Fix and save. 3. Edit it in two tabs, and save both. | Field errors beside the inputs. Create page uses the BS5 card. Stale-edit conflict shows as a global error. |
| **ADM-37** Disabled template views | Functional | Admin | 1. Open the template view selection. 2. Create a template and view each option. | Disabled views (audio, cameratrap, specimenLabel, genericLabels) are not selectable. Existing templates that use them don't crash. |
| **ADM-38** Template fields (`templateField`, `template`: manageFields, reorderFields) | Functional | Admin | 1. Open **Manage fields**. 2. Add and edit a field. 3. Drag, or use move-to-position, to reorder. 4. Reload. | Order is saved and correct after reload (no off-by-one). Field errors show beside the input. |
| **ADM-39** Template uploads | Functional | Admin | 1. Upload a CSV or other file on the template pages. 2. Try an unsupported file. | Allowed types succeed. Unsupported types are rejected with a message. |
| **ADM-40** Transcribe templates (`transcribe`: all views) | UX | Admin | 1. Open a task from each active template type (generic, specimen, questionnaire, wildlife spotter, observation with geo). 2. Fill in and submit. | Fields, dynamic rows, date widgets and tooltips render and work. The mapping tool button is hidden in the observation template (intentional—confirm). |
| **ADM-41** Validation messages on transcribe | Functional | Admin | 1. Trigger a validation **error** and a **warning**. | Errors outline the field in red (`is-invalid`). Warnings appear only in an alert. |
| **ADM-42** Validation rules (`validationRule`) | Functional | Admin | 1. List, create, edit and delete a rule, including invalid input. | CRUD works. Errors show correctly, and tables are in the standard style. |
| **ADM-43** Wildlife template tooltips | UX | Admin | 1. Open the wildlife config. 2. Hover and un-hover information icons. 3. Reopen the dialog. | No stuck or duplicate tooltips. |
| **ADM-44** Validate (`validate`) | Functional | Validator | 1. Validate tasks. 2. Open validate for an archived project. | Validation saves. Archived project redirects. |

## E. Picklists

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **ADM-45** Picklist manage (`picklist`: index/manage) | Functional | Site and Institution Admin | 1. Open **Manage picklists**. 2. Filter by institution and collection code. 3. Search the items. | List loads and the collection-code filter works. A global option is available. Institution Admins only see their institutions. |
| **ADM-46** Picklist CSV (`picklistCsv`, `uploadCsvFile`) | Functional | Admin | 1. Download a picklist CSV. 2. Upload a CSV with new values. 3. Upload a non-CSV file. | Download is correct. CSV upload loads items. Non-CSV is rejected. |
| **ADM-47** Create picklist (`ajaxCreatePicklist`) | Functional | Admin | 1. Create a picklist from the manage screen. 2. Try an empty or duplicate name. | Picklist is created and appears in the list. Bad input produces a clear message. |
| **ADM-48** Picklists for institution (`picklistsForInstitution`) | Functional | Admin | 1. Change the institution in the dropdown. | Picklist options refresh for that institution. |
| **ADM-49** Collection codes and images (`addCollectionCodeFragment`, `ajaxCreateNewCollectionCode`, `images`, `wildcount`) | Functional | Admin | 1. Add a collection code. 2. Open the images and the wildcount pages. | Modal works and the page updates. Images load. |

## F. Tutorials

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **ADM-50** Tutorial list (`tutorials`: manage) | Functional | Site Admin | 1. Open **Manage tutorials**. 2. Use the institution filter, status filter and search. 3. Sort. 4. Go to page 2 and change a filter. | Filters combine properly and keep one another's values. Changing a filter resets to page 1. |
| **ADM-51** DigiVol Tutorial List | Functional | Site Admin | 1. Click **DigiVol Tutorial List**. 2. Edit, activate/deactivate, delete one. 3. Use **Reset**. | Shows only tutorials with no institution. The mode is kept after edit, delete and reset. |
| **ADM-52** Institution Admin tutorial limits | Functional | Institution Admin | 1. Open **Manage tutorials**. 2. Select an institution you don't administer (via URL). 3. Edit/delete/toggle a tutorial from another institution (via URL). 4. Add `digivolTutorials=true` or `migrate=true` to the URL. | Only your institutions' tutorials are listed. Other institutions return no data. Edit, delete and toggle of other institutions' tutorials are refused. `migrate` and `digivolTutorials` are refused (403). |
| **ADM-53** Institution Admin with no institutions | Functional | Institution Admin whose list is empty | 1. Open **Manage tutorials**. | Empty list, not every tutorial. |
| **ADM-54** Create, update tutorial | Functional | Institution Admin | 1. Create a tutorial for your institution. 2. Try an invalid institution ID in the URL. 3. Edit and save. | Created for the selected institution. Invalid ID gives 400. |
| **ADM-55** Tutorial migration | Functional | Site Admin | 1. Use the **migrate** view to assign a tutorial to an institution. | Assignment is saved. |
| **ADM-56** Tutorial labels | UX | Admin | 1. Look at tutorials without links. | A "No Tutorial" badge appears where appropriate. |

## G. Front page, landing pages, news, achievements

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **ADM-57** Front page editor (`frontPage`: edit) | Functional | Site Admin | 1. Edit the front page. 2. Upload a JPEG/PNG hero image. 3. Upload a non-image. 4. Save with a bad value. | Valid image saved. Non-image is rejected. Field-level errors appear (the page relies on domain validation). |
| **ADM-58** Landing page admin (`landingPageAdmin`) | Functional | Site Admin | 1. Create and edit a landing page. 2. Upload a JPEG/PNG, then a wrong type. 3. Save with missing fields. | Errors show on the form with the data kept after a failed save (including the chain model key `landingPageInstance`). Wrong type is rejected. |
| **ADM-59** News items (`newsItem`) | Functional | Admin | 1. Create a news item with an image and caption. 2. Edit it. 3. Delete it. 4. Use the date picker/range controls. | Caption (up to 255 chars) is stored and shown. Date picker presets work. The featured item shows first. |
| **ADM-60** Achievements (`achievementDescription`) | Functional | Admin | 1. Open the list. 2. Create or edit with an image. 3. Use **Clear image**. 4. Open the achievement settings layout. | List paginates and sorts. Image upload and clear work. |
| **ADM-61** Leaderboard admin (`leaderBoardAdmin`) | UX | Admin | 1. Open the leaderboard admin. | Renders and saves correctly. |

## H. Forum moderation

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **ADM-62** Toggle answered / locked (`forum`: toggleTopicAnswered, toggleTopicLocked) | Functional | Moderator / admin and then volunteer | 1. As moderator, mark a topic **Answered**, **Locked**, and undo each. 2. As a volunteer, try to reply in a locked topic. 3. As a volunteer, call the toggle URL. | State changes and shows in the list and topic. Locked topics reject replies. Volunteers cannot toggle. |
| **ADM-63** Topic types (`insertForumTopic`, `updateTopic`) | Functional | Moderator | 1. Create a sticky/announcement topic if available. 2. Edit it. | The type is saved and shown. |
| **ADM-64** Delete message / topic | Functional | Moderator | 1. Delete a reply, then delete a topic. | Confirmation modal appears, and deletes work. |
| **ADM-65** Preview and quote (`previewMessage`, `previewMessageEdit`) | Functional | Any | 1. Quote an earlier post and preview. 2. Edit a message and preview. | Quoted replies are detected, and previews match what is posted. |
| **ADM-66** Old forum pages removed | Functional | Any | 1. Open `/forum/editTopic` and `/forum/postMessage`. | Clean error. No UI link leads to them. |
| **ADM-67** Forum watch lists and sort | Functional | Admin | 1. Watch a project. 2. Sort the watched list by a column. | Sorts by last reply by default. Can be changed. |

## I. Stats, reporting, notebook

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **ADM-68** Admin stats (`stats`: index) | Functional | Admin | 1. Open **Stats**. 2. Open each tab. 3. Change the date range, institution and project. | Tabs switch correctly. Numbers are consistent between tabs. Performance is acceptable on production-size data. |
| **ADM-69** Stats session filter | Functional | Admin (DB access) | 1. Use the stats filters. 2. Check `stats_session_filter` rows. | Rows are created and removed per session and project. Old rows don't build up. |
| **ADM-70** Leaderboard (`leaderBoard`) | Functional | Any | 1. View all leaderboard options. | Rankings are correct. Tables render. |
| **ADM-71** Notebook performance (`user`: notebook) | Functional | Volunteer with many tasks | 1. Open the notebook. 2. Filter, search and paginate. | List and total counts match, and load time is acceptable. |
| **ADM-72** Reports (`report`) and labels (`label`) | UX | Admin | 1. Open each report page. 2. Open label management. | Pages render in the standard style. Filters work. |
| **ADM-73** Settings, locality, collection event (`setting`, `locality`, `collectionEvent`) | UX | Admin | 1. Open each list and edit page. | Pages render. Saves work. |

## J. Global UI, layouts and shared taglibs

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **ADM-74** Main nav (`_condensedNav`, `_profileDropDown`, `_notifications`) | UX | Volunteer, Validator, Institution Admin and Site Admin | 1. Log in as each role. 2. Open every menu item and dropdown. 3. Check the notification area. | Menu items appear per role. No admin links show for volunteers. System message HTML displays. |
| **ADM-75** Layouts | UX | Admin | 1. Open one page from each layout: main, task, projectSettings, institutionSettings, achievementSettings, reporting, landingPage, transcribeTool. | Header, side nav, footer and content render. No Bootstrap 3 styles remain (old panels, wells, glyphicons). |
| **ADM-76** Global error alert (`<cl:globalErrors>`) | Functional | Admin | 1. Cause an object-level error and a field-level error in several forms (user, template, field, front page, landing page). | Object-level errors in the top alert, field errors beside the input. The same error isn't shown twice. |
| **ADM-77** Alerts (`AlertTagLib`, `bvp.alert`) | UX | Admin | 1. Trigger success, warning, error alerts. 2. Dismiss them. | Alerts have correct colours and icons. They can be closed. |
| **ADM-78** Pagination (`PaginationTagLib`) | Functional | Admin | 1. On a long list, use first, previous, next, last and numbered pages. 2. Check pages with both top and bottom paging. | Correct page opens. Current page is highlighted. Links keep the filters. |
| **ADM-79** Badges and tables (`web:badge`) | UX | Admin | 1. Review count badges and status badges on admin list pages. | Colours and text are consistent. Table style is the same across lists. |
| **ADM-80** Modals and dropdowns | UX | Admin | 1. Open and close at least one modal (confirm delete, add collection code, notebook image/badge). 2. Open dropdowns near the screen edge. | Open/close via button, **Esc** and the backdrop. Focus returns to the trigger. Dropdowns don't clip. |
| **ADM-81** Tooltips and popovers | UX | Admin | 1. Hover, focus and tap icons with tooltips. | Tooltips appear and disappear (no qTip remains). |
| **ADM-82** Plugin replacements | UX | Admin | 1. Use the datepicker, colour picker, selects with search, on/off switches and file inputs wherever they appear (news, achievements, picklists, project settings). | Each works and posts the correct value. Nothing is missing after removal of bootstrap-select, bootstrap-switch and bootstrap-notify. |
| **ADM-83** Icons | UX | Admin | 1. Scan all main admin screens for missing or wrong icons (see `doc/bootstrap-icons-migration.md`). 2. Check Facebook and Twitter share icons. | No blank icons. Icons built from code (runtime-named) display. |
| **ADM-84** Browser console | Functional | Admin | 1. With dev tools open, visit the main admin pages. | No 404s for removed assets (Bootstrap 3, Font Awesome, qTip, jQuery UI) and no JavaScript errors. |
| **ADM-85** Accessibility | UX | Admin | 1. Keyboard-only through a form and a modal. 2. Check icon-only buttons with a screen reader. | Focus is visible, icon-only controls have labels, and modals trap focus. |
| **ADM-86** Responsive check | UX | Admin | 1. Review the dashboard, a long table and a settings page at phone and tablet widths. | Tables scroll or collapse. No content is cut off. |

## K. Data and infrastructure

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **ADM-87** Flyway migrations | Functional | DBA / Admin | 1. Start the app on a production copy. 2. Check the Flyway history. 3. Check `field` indexes, `stats_session_filter` and `news_item.image_caption`. | All three migrations apply once and the app starts. Index build time is acceptable. |
| **ADM-88** File upload hardening | Functional | Admin | 1. Upload a file with a hostile name (`../x.png`, double extension). 2. Upload a file with a mismatched extension and content type. | Saved name is a hash with an extension that matches the content type. No path traversal. |
| **ADM-89** CSV upload allow-list | Functional | Admin | 1. Upload a CSV from Windows or Excel. 2. Upload a binary file named `.csv`. | CSV works. The wider `application/octet-stream` allowance is reviewed for risk. |
| **ADM-90** Export | Functional | Admin | 1. Run a project export. | Export completes with the correct data. |
| **ADM-91** Version | Functional | Admin | 1. Check the version in the footer or about information. | Shows 6.3.2-SNAPSHOT. |

---

## Bug Template (copy one per issue)

```
Bug ID:              (e.g. BUG-ADM-001)
Test ID:             (e.g. ADM-52)
Tester / date:
Environment:         (URL, build/version, branch/commit)
Role used:           Site Admin / Institution Admin / Validator / Volunteer
Browser / device:
Screen size:         Desktop / Tablet / Phone
Page / URL:
Type:                Functional / UX (BS5)

Steps to reproduce:
1.
2.
3.

Expected result:

Actual result:

Severity:            Blocker / Major / Minor / Cosmetic
Regression?          Yes (worked on 6.3.1) / No / Unknown
Console errors / server log excerpt:

Screenshot / recording attached: Yes / No
Notes / suggested fix:
```
