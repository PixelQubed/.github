# README guide for PixelQubed projects

For anyone, person or agent, writing or changing a plugin's `README.md` or user documentation. This guide and the
generator are the approved standard for every PixelQubed plugin, including new ones. Art, colours and the generator are
described in [README.md](README.md).

## Start here

A README helps someone decide whether to install, and get them to first use. Everything else lives in `docs/`.

1. Start from [templates/README.template.md](templates/README.template.md).
2. Keep it short: about 100 lines of Markdown and 500 words of prose at most.
3. Keep anything that would change the decision to install **in the README**, in plain sight.
4. Move detail into `docs/`. Never delete it to meet a length target.
5. Use full `https://` addresses for every link and image in a README.
6. Run `Test-Readme.ps1`, then look at the rendered page.

```powershell
pwsh -NoProfile -File branding/Test-Readme.ps1 -Repository <plugin checkout> -Product <slug>
```

Standing rules: documentation work changes no runtime code or version and publishes nothing. Work on a `docs/…` branch
and leave other work alone. Do not push without the owner's approval. PixelQubed is the only creator identity: add no
other studio, company or maker's logo. Credit for other people's code stays.

## Where information belongs

Documentation is a hierarchy. Ask in this order and stop at the first yes.

| Question | Home |
| --- | --- |
| Would someone decide differently about installing if they did not know it? | README, visible |
| Is it needed to get from nothing to first use? | README |
| Is it legal text, vulnerability reporting or release history? | `LICENSE`, `THIRD_PARTY_NOTICES.md`, `SECURITY.md`, `CHANGELOG.md`, `CONTRIBUTING.md` at the root, linked |
| Is it needed only after installing? | `docs/`, for example getting started, configuration, troubleshooting |
| Does it explain how the product is built, tested or released? | `docs/`, for example architecture, qualification, development |
| Is it already written somewhere? | Link to it. Do not write it twice |

A typical layout. Create a file only when there is something real to put in it, and keep existing names that code or
other documents refer to.

| File | Reader's question |
| --- | --- |
| `docs/getting-started.md` | How do I use it? |
| `docs/install.md` | Which other ways are there to install, upgrade, roll back or remove it? |
| `docs/configuration.md` | What can I change? |
| `docs/safety.md` | What does it guarantee, and where are the limits? |
| `docs/compatibility.md` | Will it work on my setup? |
| `docs/interoperability.md` | How does it work with other plugins? |
| `docs/troubleshooting.md` | Something is wrong. What now? |
| `docs/architecture.md`, `qualification.md`, `development.md`, `release.md` | How is it built, proven and shipped? |

## README structure

In this order. Everything is required unless marked optional.

| # | Section | Content |
| --- | --- | --- |
| 1 | Banner | The product's `banner.svg`, first line. It replaces the `#` title |
| 2 | Badges | npm version, minimum OpenCode Desktop version, licence, Buy me a brew |
| 3 | Introduction | Two or three sentences: what it is, where it appears, minimum and tested versions |
| 4 | Features | Four to six one-line bullets. No heading needed |
| 5 | Screenshot | One real capture of the main thing it does |
| 6 | `## Install` | One command, then how to open it. Link to the other routes |
| 7 | `## Compatibility and limits` | Security boundary, supported and untested environments, limitations that matter |
| 8 | `## Documentation` | A short list of links, each with a few words on what it answers |
| 9 | `## More from PixelQubed` | The generated block |
| 10 | `## Support` | The standard wording |
| 11 | `## Licence` | One or two lines, links, third-party attribution |

Optional: a second screenshot, only for a substantially different function; a short demonstration video; a short options
table, only if the product cannot be used without setting one.

Not in a README: option references, walkthroughs, galleries, architecture, test records, release procedure, roadmaps,
changelog entries, tables of contents and navigation lines.

### Banner and badges

```markdown
![OpenCode Wide Mode: let conversations, settings and dialogs use the screen you have.](…/branding/assets/opencode-wide-mode/banner.svg)
```

The alt text is the full product name and the tagline, because the banner is the page title. The navigation cards'
alt text comes with the generated block and names the plugin and what it is for.

Four badges, in the order above, all `style=flat-square`. The npm badge takes the product accent, the version and
licence badges `3B3350`, the support badge Ko-fi coral `FF5E5B`. No download, star, build or "made with" badges.

### Features

Say what the reader can do, in the words of the interface.

- Good: **Preview every change.** Installs and removals show the configuration diff and wait for you to confirm.
- Poor: **Powerful plugin management** with a seamless, effortless experience.

### Screenshots and demonstrations

- Real captures of the current interface from an isolated profile: no mock-ups, accounts, keys or live data.
- No personal filesystem paths. Run the demonstration profile from a neutral folder such as `C:\Users\Public\…`, and
  look at every capture before committing it.
- Dark theme, 100 % scaling, the same window size across products. Crop to the part that matters.
- Roughly 2:1 or wider, about 900 px wide, under 250 KB, so it does not fill the screen.
- Do not make someone else's content the subject. Label demonstration values. Recapture when the interface changes.
- Put further captures and walkthroughs in `docs/`.
- Show wide captures at full width, one under another. In a two-column table GitHub shrinks them until they cannot be
  read.
- A video is optional, under 30 seconds and clear without sound. GitHub plays only uploaded attachments inline, so keep
  a still beside it.

### Install

```powershell
opencode plugin add @pixelqubed/opencode-wide-mode
```

One command that can be pasted, in a `powershell` block, **without a version number**, so that it installs the current
published release. Follow it with what to do next (reload, where to open it) and one link to the other routes.

Pinned commands belong in `docs/install.md`. Before writing one, confirm that version is on npm:

```powershell
npm view @pixelqubed/opencode-wide-mode version
```

### Compatibility, limits and security

Keep these visible: no `<details>`, no "see here" in place of the fact.

- What the product can do to the user's machine, configuration or data, and what it sends off the machine.
- The security boundary, for example that installed plugins run with OpenCode's permissions.
- Supported versions, and platforms **tested**. Say "not tested" where that is the truth.
- Experimental APIs it depends on, and known problems a user is likely to meet.

State only what the code or a recorded test supports. Do not write "safe", "secure" or "compatible with everything".
Vulnerability reporting stays in `SECURITY.md`; link it here. Longer security or privacy explanation goes in `docs/`.

### Links

- In `README.md`: full addresses, because it is also read on npm, in catalogues and from an installed package, which
  does not contain `docs/`.
  - Documents: `https://github.com/PixelQubed/<slug>/blob/main/docs/…`
  - Images: `https://raw.githubusercontent.com/PixelQubed/<slug>/main/docs/screenshots/…`
- Between documents in `docs/`: relative links.
- Do not use `#anchor` links in a README. Extension Manager shows them as plain text.
- Name links by their subject ("Configuration"), not "click here".
- Check for incoming links, in code too, before renaming a document or a heading.

### Licence and attribution

The full licence stays in `LICENSE`. The README says which licence, links it, and keeps every attribution a licence or
`THIRD_PARTY_NOTICES.md` requires. Do not change licensing as part of a documentation change.

### More from PixelQubed

Paste `branding/snippets/<slug>.md` unchanged, comments included. It is generated from `products.json` and lists the
other **released** products only. To change a card, change the manifest and rebuild.

### Support

Word for word:

```markdown
## Support

If you've found this project useful and fancy buying me a brew, you can support my work on Ko-fi. Contributions are
always appreciated, but never expected. ☕

[Buy me a brew](https://ko-fi.com/pixelqubed)
```

Everything stays free. No feature is held back for supporters, and no product prompts for money in its interface.

## Voice

UK English, plain and specific. Say what it does, what it does not do and what has not been tested. Avoid "powerful",
"seamless", "effortless", "supercharge", "unlock", "game-changing", rhetorical questions and exclamation marks.
Sentence-case headings without emoji.

## Rendering

Write plain Markdown. A README is read in three places with different rules.

| Place | What is known | How |
| --- | --- | --- |
| GitHub | Strips `style`, `class`, `<style>` and inline SVG. Keeps `align`, `width`, `<picture>`, `<details>` and linked images set side by side. Removes comments | GitHub's Markdown API, 2026-12-08 |
| npm | Rewrites relative images and links to the repository's `HEAD`. The README column is about 635 px on a 1024 px window. Takes the README from the published version, so changes appear at the next release | Live page of Extension Manager 1.1.1, 2026-12-08 |
| Extension Manager | Reduces raw HTML to text, except `<img>` and `<br>`. Removes comments. Shows `#anchor` links as text. Loads only `https` images | Its parser, `src/core/markdown.ts` |

So: no HTML (comments are fine), no `<picture>` or `<details>`, no `width=`. Images carry their own size.

Shared art is loaded from `raw.githubusercontent.com/PixelQubed/.github/main/branding/assets/`. Published READMEs keep
those addresses, so a file there is never renamed, moved or deleted while a published version points at it.

After a change, look at the page in GitHub light and dark, at a phone width and a desktop width. Report which of these
you looked at. A local imitation of GitHub is not GitHub, and an unpublished README has not been seen on npm.

## Accessibility

- Alt text on every image saying what it conveys. Only the decorative divider has empty alt text.
- Nothing important exists only in a picture. Commands, warnings and requirements are text.
- Heading levels do not skip. Tables have a header row.
- Art meets 4.5:1 for text and 3:1 for icons. Measure again when a colour changes.

## Keeping it current

At each release, in the same change:

- Add the `CHANGELOG.md` entry.
- Update the minimum and tested versions in the badge, introduction, limits and `docs/compatibility.md`.
- Check that any pinned version is the one being published.
- Touch the README only if a headline feature, the install route or a limit changed. New detail goes in `docs/`.
- Recapture screenshots that no longer match.
- Look at the npm page once the version is published.

Do not publish a package version only to update its README. npm picks the change up at the next scheduled release.

Release notes start from [templates/RELEASE_NOTES.template.md](templates/RELEASE_NOTES.template.md).

## Shortening a long README

1. List every section and give each a destination: stays, an existing document, or a new one.
2. Move text as it stands. Merge with existing text only where both say the same thing; keep the fuller statement.
3. Write the short README last.
4. Compare with the old version fact by fact: commands, versions, paths, warnings, limits, attribution.
5. Run `Test-Readme.ps1`. It checks links and anchors in the README and `docs/`.

## Before asking for approval

- [ ] A new reader learns what it does, why it helps, whether their version is supported, how to install and open it,
      and where to read more.
- [ ] Consequential warnings and limits are visible in the README.
- [ ] Nothing was lost; moved text can be pointed to.
- [ ] `Test-Readme.ps1` passes and the page was looked at.
- [ ] Only documentation changed.
- [ ] The report says what was checked and what was not.
