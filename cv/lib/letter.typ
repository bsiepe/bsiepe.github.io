// Cover letters and application documents in the general style of the CV: the
// same font, link colour, and section headings, read from data/ like the CV,
// but without the CV's large header. Letters get a compact letterhead (name,
// email, website, office address); other documents only a title and a footer
// with name and page.
// Content (the letters themselves) does not belong in this public repo.
//
// Preview: typst watch --root . --font-path fonts --ignore-system-fonts cv/examples/letter.typ
// From a repo that includes this one as a submodule at site/:
//   typst compile --root . --font-path site/fonts --ignore-system-fonts --input data=/site/data/ letter.typ
// and import "/site/cv/lib/letter.typ".

#import "@preview/academicv:1.1.0": setrules
#import "cv.typ": cv-settings, my-name, load, get, visible, pub-markup, amount, year-of, compress-years, cap

// ---------------------------------------------------------------- shared frame

// Page, fonts, and headings for every application document. `footer` is
// content for the left of the footer line; page numbers appear when there is
// more than one page.
#let frame(title, font, fontsize, profile, footer, body) = {
  let settings = cv-settings(font, fontsize: fontsize)

  set document(title: title + ", " + my-name(profile), author: my-name(profile))
  set page(
    paper: "a4",
    margin: (x: 2.2cm, top: 2cm, bottom: 2.2cm),
    footer: context {
      let n = counter(page).final().first()
      let parts = (footer, if n > 1 [#counter(page).display() / #n]).filter(x => x != none)
      align(center, text(size: 0.8em, parts.join(h(0.6em) + sym.dot.c + h(0.6em))))
    },
  )
  show: doc => setrules(settings, doc)
  // Ragged right, as in the CV; running prose gets a little more leading than CV entries.
  set par(justify: false, leading: 0.55em, spacing: 1em)

  // Section headings as in the CV (semibold, 1.1 x body size, rule 0.6pt);
  // subheadings as the CV's subheadings (semibold, flush left).
  show heading.where(level: 2): it => block(above: 1.8em, below: 0.9em, sticky: true, width: 100%, {
    text(size: 1.1em, weight: "semibold", it.body)
    v(-0.6em)
    line(length: 100%, stroke: 0.6pt)
  })
  show heading.where(level: 3): it => block(above: 1.3em, below: 0.6em, sticky: true, text(weight: "semibold", it.body))

  body
}

#let today = datetime.today().display("[day padding:none] [month repr:long] [year]")
#let with-prefix(profile) = (get(profile.name, "prefix"), my-name(profile)).filter(x => x != none).join(" ")

// Name left; email and website right; office address below in small type; thin rule.
#let letterhead(profile) = {
  let email = profile.email.at(get(profile.email, "letter", default: get(profile.email, "cv", default: "work")))
  let web = profile.website
  grid(
    columns: (1fr, auto),
    align: (left + bottom, right + bottom),
    text(size: 1.25em, weight: "semibold", with-prefix(profile)),
    text(size: 0.9em)[#link("mailto:" + email, email) #h(0.4em)#sym.dot.c#h(0.4em) #link(web, web.split("//").last())],
  )
  let address = get(profile.affiliation, "postal_address")
  // Items never break inside, so a long address wraps between them.
  if address != none { block(above: 0.5em, text(size: 0.8em, address.map(box).join(", "))) }
  block(above: 0.6em, below: 1.4em, line(length: 100%, stroke: 0.6pt))
}

// ---------------------------------------------------------------- letter

#let letter(
  recipient: none,      // e.g. [Prof. Dr. A. B., University of X]
  date: today,
  subject: none,        // bold line above the opening, e.g. [Application: Assistant Professor of ...]
  opening: none,        // e.g. [Dear Prof. Dr. B., dear members of the hiring committee,]
  closing: [Kind regards,],
  signature: none,      // e.g. image("signature.png", width: 5em)
  attachments: (),      // listed at the end, e.g. ("CV", "Key publications")
  attachments-label: [Attachments], // e.g. [Anlagen] for a German letter
  font: sys.inputs.at("font", default: "libertinus"),
  fontsize: 11pt,
  profile: none,        // defaults to data/profile.yml
  body,
) = {
  let profile = if profile == none { load("profile") } else { profile }
  show: frame.with("Cover letter", font, fontsize, profile, none)

  letterhead(profile)
  grid(columns: (1fr, auto), column-gutter: 2em, recipient, date)
  v(1.2em)
  if subject != none { block(below: 1.2em, text(weight: "semibold", subject)) }
  if opening != none { opening; parbreak() }
  body
  parbreak()
  block(above: 1.5em, breakable: false, {
    closing
    if signature != none { block(above: 0.6em, below: 0.6em, signature) } else { v(1.5em) }
    with-prefix(profile)
  })
  if attachments.len() > 0 {
    block(above: 2em, text(size: 0.85em)[#attachments-label: #attachments.join(", ")])
  }
}

// ---------------------------------------------------------------- other documents

// Concept, key publications, funding, teaching, ...: a centred title and a
// footer with name, title, and page. Use == for sections and === for subsections.
#let attachment(
  title: none,
  font: sys.inputs.at("font", default: "libertinus"),
  fontsize: 11pt,
  profile: none,
  body,
) = {
  let profile = if profile == none { load("profile") } else { profile }
  let footer = (my-name(profile), title).filter(x => x != none).join(h(0.6em) + sym.dot.c + h(0.6em))
  show: frame.with(if title != none { title } else { "Application" }, font, fontsize, profile, footer)
  if title != none { align(center, block(below: 1.4em, text(size: 1.3em, weight: "semibold", title))) }
  body
}

// ---------------------------------------------------------------- publications

#let find-pub(id) = {
  let p = load("publications").find(p => p.id == id)
  assert(p != none, message: "unknown publication id: " + id)
  p
}

// In-text citation of own publications, APA style, linked to the DOI:
// #pubcite("siepe-openesm")  ->  (Siepe et al., 2026)
// #pubcite("a", "b", prefix: "see, e.g.,")
#let pubcite(..ids, prefix: none) = {
  let one(id) = {
    let p = find-pub(id)
    let fam = p.authors.map(a => a.family)
    let who = if fam.len() == 1 { fam.first() } else if fam.len() == 2 { fam.join(" & ") } else { fam.first() + " et al." }
    let s = who + ", " + str(p.year)
    let doi = get(p, "doi", default: get(p, "preprint_doi"))
    if doi != none { link("https://doi.org/" + doi, s) } else { s }
  }
  [(#if prefix != none [#prefix ]#ids.pos().map(one).join("; "))]
}

// Full reference as in the CV: bold own name, †/‡ markers, artifact links.
#let pubref(id, max-authors: 20) = eval(pub-markup(find-pub(id), (max-authors: max-authors, contributions: false)), mode: "markup")

// Numbered list of references, each with an optional note below:
// #key-publications(
//   (id: "siepe-openesm", note: [Introduces ...]),
//   (id: "siepe-simulation-studies-template"),
// )
#let key-publications(..items) = {
  let items = items.pos()
  enum(spacing: 2em, ..items.map(it => {
    pubref(it.id)
    if get(it, "note") != none { block(above: 0.8em, emph(it.note)) }
  }))
  let ps = items.map(it => find-pub(it.id))
  if ps.any(p => get(p, "shared_first") != none or get(p, "shared_second") != none) {
    block(above: 1.5em, text(size: 0.85em)[#super[†] Shared first authorship. #h(0.8em) #super[‡] Shared second authorship.])
  }
}

// ---------------------------------------------------------------- tables

// Booktabs-style table: heavy rules top and bottom, light rule under the header.
#let rule-table(columns, header, rows, align: auto, footer: ()) = table(
  columns: columns,
  stroke: none,
  inset: (x: 0pt, y: 0.45em),
  column-gutter: 1.2em,
  align: align,
  table.hline(stroke: 0.6pt),
  table.header(..header.map(h => strong(h))),
  table.hline(stroke: 0.4pt),
  ..rows.flatten(),
  ..if footer.len() > 0 { (table.hline(stroke: 0.4pt), ..footer) },
  table.hline(stroke: 0.6pt),
)

// Grants from data/grants.yml, newest first.
// kinds:  values of `kind` to include (research-grant, internal-grant, travel-grant,
//         conference-funding, scholarship).
// total:  print a sum row (only when all amounts are in one currency).
// rename: per-application names, keyed by the grant's `name` in grants.yml.
// notes:  extra lines per grant (e.g. progress), keyed by `name`; applies to all
//         grants of that name.
#let funding-table(kinds: ("research-grant", "internal-grant"), total: false, rename: (:), notes: (:)) = {
  let gs = visible(load("grants")).filter(g => g.kind in kinds).sorted(key: g => g.date).rev()
  let roles = (pi: "Principal investigator", co-applicant: "Co-applicant")
  let rows = gs.map(g => (
    year-of(g.date),
    {
      text(weight: "semibold", rename.at(g.name, default: g.name))
      let detail = get(g, "project_title", default: get(g, "purpose"))
      if detail != none { linebreak(); emph(detail) }
      if get(g, "role") != none { linebreak(); roles.at(g.role, default: g.role) }
      if g.name in notes { linebreak(); notes.at(g.name) }
    },
    if get(g, "amount") != none { amount(g.amount) + if get(g, "amount_note") != none { " " + g.amount_note } },
  ))
  let amounts = gs.map(g => get(g, "amount")).filter(a => a != none)
  let sum = if total and amounts.len() > 0 and amounts.all(a => a.currency == amounts.first().currency) {
    amount((value: amounts.map(a => a.value).sum(), currency: amounts.first().currency))
  }
  rule-table((auto, 1fr, auto), ([Year], [Grant], [Amount]), rows, align: (left, left, right),
    footer: if sum != none { ([], [*Total*], [*#sum*]) } else { () })
}

// Courses from data/teaching.yml, most recent first.
// notes: extra lines per course (e.g. your role), keyed by the course's `title`.
#let teaching-table(notes: (:)) = {
  let levels = (bachelor: "Bachelor’s", master: "Master’s", doctoral: "Doctoral", mixed: "Mixed")
  let ts = visible(load("teaching")).sorted(key: t => t.years.map(str).sorted().last()).rev()
  let rows = ts.map(t => (
    compress-years(t.years),
    {
      text(weight: "semibold", t.title)
      linebreak(); t.institution
      if get(t, "description") != none { linebreak(); t.description }
      if t.title in notes { linebreak(); notes.at(t.title) }
    },
    if get(t, "level") != none { levels.at(t.level) } else if get(t, "kind") != none { cap(t.kind.replace("-", " ")) },
  ))
  rule-table((auto, 1fr, auto), ([Year(s)], [Course, institution, content], [Level]), rows, align: (left, left, right))
}
