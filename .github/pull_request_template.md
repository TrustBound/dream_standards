<!-- dream_quality:start -->

## Checklist

**Do not tick a box unless you did the check. If you did not do it, do it now, and then tick it.**

The ticks are true for everything in this pull request until it is merged. If a later change touches an item, do that check again. If this change has nothing for an item, the check is done: tick it.

- [ ] **A new function does a job that no function of the package does yet.**
  <details><summary>How to check</summary>

  1. For each function that the change adds, say in one sentence what it does.
  2. Search the package for a function that already does that job, also under another name.
  3. Where two functions have the same body, ask whether they state one fact or two, such as two defaults that are both 10.

  **Good:** Each new function does a job that no other function does, and two bodies that are the same state two different facts.

  **If not:** Call the function that exists, and delete the new one.

  </details>
- [ ] **The section Why This Change Was Made gives the reason, not the diff again.**
  <details><summary>How to check</summary>

  1. Read the section ## Why This Change Was Made of each commit.
  2. For each line, ask whether it says why the change was needed, or only says again what the diff shows.

  **Good:** Each line gives a reason that the diff does not show.

  **If not:** Write the problem that the change solves, or the need that it meets.

  </details>
- [ ] **The title of a commit names its main subject.**
  <details><summary>How to check</summary>

  1. Read the title of each commit next to the titles of the commits before it.
  2. Ask whether the title alone tells this commit from each other one.
  3. Read the diff, and ask whether the title is true of it.

  **Good:** The title names the main subject, and the diff does what it says.

  **If not:** Name the main subject of the change in the title.

  </details>
- [ ] **Humor is only in the note, and never about a person, a project or a tool.**
  <details><summary>How to check</summary>

  1. Read each section of the message of each commit, and find each joke.
  2. Check that each joke is in ## Note to Future Engineer, after the useful fact.
  3. Check that no joke is about a person, a project or a tool.

  **Good:** Each joke is in the note, after the fact, and laughs with the reader.

  **If not:** Move the joke into the note, after the fact. Take out a joke about a person, a project or a tool.

  </details>

<!-- dream_quality:end -->
