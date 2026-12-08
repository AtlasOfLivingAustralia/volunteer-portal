# UAT Plan 1: Volunteer / Non-Admin Testers

**Scope:** DG-255 (Bootstrap 3 → 5 migration). Compares merge-base `4bd63b62` (6.3.1-SNAPSHOT) with the branch `feature/dg-255-bootstrap5` (6.3.2-SNAPSHOT).
**Who:** Everyday volunteers. No admin rights needed.
**Test on:** a computer (wide screen) **and** a phone or tablet if you have one. Try one browser you normally use.

## Watch-Outs / Known Risk Areas
- **Buttons that do nothing**: pop-up windows (modals), drop-down menus and the "More / Less" toggles were all rewritten. If you click something and nothing happens, report it.
- **Icons**: every small picture (icons) was swapped for a new icon set. Look for **blank squares, missing icons or icons that don't make sense**.
- **Transcribe screens**: all transcription pages were redone. Check that you can type, save, skip and submit.
- **Form errors**: error messages now appear next to the box that has the problem (red outline). Warnings are shown in a message box only.
- **Layout on small screens**: text running off the screen, buttons overlapping, tables you can't scroll.
- **Pages removed**: the old "Get Involved" page, old task summary page and some old user pages no longer exist. Tell us if a link takes you to an error page.
- **Archived expeditions** now behave differently (see VOL-12).

## How to use this plan
- Tick Pass / Fail on each test. Use the bug template at the bottom for each problem.
- **Type** is either **Functional** (does it work?) or **UX** (does it look right and is it easy to use?).

---

## Tests

### Home page and navigation

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **VOL-01** Home page (`/`, index, front page) | UX | Not logged in | 1. Open the DigiVol home page. 2. Scroll to the bottom. 3. Look at the pictures, headings and buttons. | Page looks tidy. Pictures are not stretched or squashed. Nothing overlaps. Icons show properly. |
| **VOL-02** Top menu (nav bar) | Functional | Logged in as a volunteer | 1. Click each item in the top menu. 2. Click your name / picture at the top right. 3. Click each choice in that drop-down. | Every menu opens and each link goes to the right page. The drop-down closes when you click elsewhere. |
| **VOL-03** Top menu on a phone | UX | Phone or narrow browser window | 1. Make the window narrow (or use a phone). 2. Tap the menu button (three lines). 3. Tap a few items. | Menu opens and closes. All items can be tapped and read. |
| **VOL-04** Contact and About pages | UX | Any | 1. Open **About**. 2. Open **Contact**. | Both pages read well and nothing is cut off. |
| **VOL-05** Old "Get Involved" page | Functional | Any | 1. Look for any "Get Involved" link on the site. | No link leads to an error page. (This page was removed.) |

### Logging in and your profile

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **VOL-06** My stats / profile (`user`: myStats, show) | UX | Logged in | 1. Open your profile from the top-right menu. 2. Look at your numbers, badges and achievements. | Your stats, badges and achievements show. Your initials appear if you have no picture. Nothing is missing or overlapping. |
| **VOL-07** Edit my details (`user`: edit, update) | Functional | Logged in | 1. Open **Edit** on your profile. 2. Change your first name. 3. Save. 4. Try saving with a required box left empty. | Saving works. An empty required box shows a red outline with a message beside it, and your other typing is kept. |
| **VOL-08** Notebook (`user`: notebook) | Functional | Logged in, with some transcribed tasks | 1. Open **Notebook**. 2. Click through the tabs. 3. Use the search box. 4. Click a task to see its details or picture. 5. Click a badge to see its pop-up. 6. Use the page numbers. | Lists load promptly. Search works. Pop-ups open and close. Page numbers move between pages. |
| **VOL-09** Achievements (`achievementDescription`) | UX | Logged in | 1. Open the page showing achievements / badges. | Achievements and their pictures display. Earned and unearned are easy to tell apart. |
| **VOL-10** Opt-out list (`user`: listOptOut) | Functional | Logged in | 1. Open the page for opting out of emails or notices, if you have one. 2. Add an entry, then remove it. | The item is added and removed. A confirmation pop-up appears for removal. |

### Finding expeditions

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **VOL-11** Expedition list (`project`: index/list) | Functional | Any | 1. Open the expeditions page. 2. Type a word into the search box and search. 3. Switch between the thumbnail and list view if offered. 4. Use the page numbers (top and bottom). | Results match the search. Both views work. Page numbers work at the top and the bottom. |
| **VOL-12** Archived expedition | Functional | An archived expedition is available | 1. Open an archived expedition. 2. Try to start transcribing or validating a task in it. | You are taken to the expedition page, not a transcribe screen. The task list only shows **View Data** (no transcribe button). |
| **VOL-13** Expedition page (`project`: index) | UX | Any | 1. Open any expedition. 2. Check the progress bar, pictures, description and buttons. 3. Open a tutorial link if there is one. | Progress bar and image display. Tutorial link opens the right tutorial. |
| **VOL-14** Task list inside an expedition (`task`: list) | Functional | Logged in | 1. In an expedition, open the task list. 2. Use the search and the filters. 3. Click through pages. | List filters and pages work. Status labels (badges) are readable. |
| **VOL-15** Institution page (`institution`) | UX | Any | 1. Open an institution from the list. 2. Look at the logo, projects and contact box. | Logo and projects display. The contact area is tidy. |

### Transcribing (most important)

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **VOL-16** Start a transcription (`transcribe`: task) | Functional | Logged in | 1. Open an expedition. 2. Click to transcribe a task. 3. Type in several boxes. 4. Click **Save** or **Submit**. 5. Do it again for a second task. | The picture and the form appear together. Typing works. Saving moves you on. Your work is kept. |
| **VOL-17** Picture tools | Functional | On a transcribe screen | 1. Use zoom in, zoom out, rotate and move on the picture. 2. Use the full-screen option if present. | Controls work and the buttons have icons you can recognise. |
| **VOL-18** Form errors and warnings | Functional | On a transcribe screen | 1. Put something wrong into a box (for example, letters in a number box). 2. Submit. | A red outline appears on the box with a message. Warnings appear in a message box only. You can fix the box and submit again. |
| **VOL-19** Date boxes | Functional | A task with a date field | 1. Click in the date box. 2. Pick a date from the calendar. 3. Type a date instead. | Calendar opens and the date is entered correctly. Day, month and year labels make sense. |
| **VOL-20** Drop-down and pick lists | Functional | A task with a list field | 1. Click a list box. 2. Pick an item. 3. Start typing in the box. | The list opens and your choice is kept. |
| **VOL-21** Extra rows (repeating fields) | Functional | A task that has "add row" fields | 1. Click **Add row**. 2. Fill it in. 3. Remove a row. | Rows add and remove cleanly. Nothing disappears unexpectedly. |
| **VOL-22** Help and tool tips | UX | On a transcribe screen | 1. Hover or tap the **?** or info icons beside boxes. | A small tip appears and goes away when you move off. |
| **VOL-23** Transcribing on a phone or tablet | UX | Tablet or narrow window | 1. Open a task. 2. Try the picture and the form. | Both can be used. Form buttons can be reached without awkward scrolling. |
| **VOL-24** Tutorial from a task | Functional | Expedition with a tutorial | 1. In a transcribe screen, open the tutorial or help link. | The correct tutorial opens. If none exists, there is a clear message rather than an error. |
| **VOL-25** Templates switched off | Functional | Any expedition | 1. Open expeditions of different kinds (labels, camera trap, audio). | No expedition crashes. If an expedition uses a switched-off style, you see a message instead of an error page. |
| **VOL-26** Wildlife Spotter / camera trap pictures | UX | A Wildlife Spotter expedition | 1. Open a task. 2. Move through the picture carousel. 3. Open the information tips. | Pictures display in the right size. Next/Previous work. Tool tips show once and don't stick. |

### Validating (for validators only)

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **VOL-27** Validate a task (`validate`) | Functional | Logged in as a validator | 1. Open a task to validate. 2. Mark it valid, or change something. 3. Submit. | Your choice is saved and the next task appears. |
| **VOL-28** Validate an archived expedition | Functional | Archived expedition | 1. Try to open validation for an archived expedition. | You are sent to the expedition page. |

### Forum

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **VOL-29** Forum home (`forum`: index) | UX | Logged in | 1. Open **Forum**. 2. Look at the lists. 3. Click a column heading to sort. | Topics list tidy and readable. Sorting changes the order (last reply, newest and so on). |
| **VOL-30** Read a topic (`forum`: viewForumTopic) | UX | Logged in | 1. Open a topic. 2. Scroll through replies. | Messages are readable with names and dates. |
| **VOL-31** Start a topic | Functional | Logged in | 1. Click **New topic**. 2. Fill in title and message. 3. Preview. 4. Post. 5. Try with the title empty. | Topic is created. Preview shows your message. An empty title shows a clear message, and your text is kept. |
| **VOL-32** Reply and quote | Functional | Logged in | 1. Open a topic. 2. Click **Reply**. 3. Use **Quote** on an earlier message. 4. Preview. 5. Post. | The quote appears in the reply and the reply is posted. |
| **VOL-33** Edit / delete my own message | Functional | Logged in | 1. Edit one of your own messages and save. 2. Delete a message you own. | Edit saves. Delete asks to confirm in a pop-up first. |
| **VOL-34** Watch a topic or expedition | Functional | Logged in | 1. Click the **Watch** button on a topic. 2. Click it again. | It switches between watching and not watching, and the icon changes. |
| **VOL-35** Formatting help | UX | Logged in | 1. In the message box, open the formatting help. | Help opens and can be closed. |

### News, leaderboard, stats

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **VOL-36** News (`newsItem`) | UX | Any | 1. Open the news page. 2. Open a news item. | Items show with pictures. Captions appear under pictures where they were set. |
| **VOL-37** Leaderboard (`leaderBoard`) | UX | Any | 1. Open the leaderboard. 2. Switch between the options (for example, month or all-time). 3. Open "describe badges". | Names and counts display correctly. Tabs and buttons switch lists. |
| **VOL-38** Statistics page (`stats`) | UX | Any | 1. Open the **Stats** page. 2. Click through each tab. 3. Change any date or filter. | Charts and numbers load. Tabs switch. Nothing overlaps on a small screen. |
| **VOL-39** Home page counters | Functional | Any | 1. Look at the totals on the home page. | Numbers show and aren't blank or "NaN". |

### Other

| ID & Area | Type | Preconditions / Role | Steps | Expected Result |
|---|---|---|---|---|
| **VOL-40** Custom landing page (`project`: customLandingPage) | UX | A custom landing page exists | 1. Open it. | Page looks tidy. Images and text fit the screen. |
| **VOL-41** Messages and alerts | UX | Any | 1. Do something that shows a message (for example, save your profile or post in the forum). | The coloured message box appears with a readable message, with no heading text left over, and can be closed. |
| **VOL-42** Keyboard only (accessibility) | UX | Any | 1. Press **Tab** repeatedly on the home and transcribe pages. 2. Press **Enter** on a button. 3. Open a pop-up and press **Esc**. | You can see where you are on the page. Buttons work with Enter. Esc closes the pop-up. |
| **VOL-43** Large text | UX | Any | 1. Make the browser text bigger (**Ctrl and +**, or **Cmd and +**). | Text stays readable, with nothing overlapping. |

---

## Bug Template (copy one per issue)

```
Bug ID:            (e.g. BUG-VOL-001)
Test ID:           (e.g. VOL-16)
Your name / date:
Device and browser: (e.g. iPad, Safari / Windows laptop, Chrome)
Screen size:       Computer / Tablet / Phone
Page address (URL):

What I was trying to do:

What I did (steps):
1.
2.
3.

What I expected:

What actually happened:

Severity:          Blocker (can't continue) / Major / Minor / Looks wrong only
Screenshot attached: Yes / No
```
