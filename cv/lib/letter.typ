// Cover letters and application documents in the CV's look: the same academicv
// header, font, link colour, and section headings, read from data/ like the CV.
// Content (the letters themselves) does not belong in this public repo.
//
// Preview: typst watch --root . --font-path fonts --ignore-system-fonts cv/examples/letter.typ
// From a repo that includes this one as a submodule at site/:
//   typst compile --root . --font-path site/fonts --ignore-system-fonts --input data=/site/data/ letter.typ
// and import "/site/cv/lib/letter.typ".

#import "@preview/academicv:1.1.0": setrules, showrules, layout-header
#import "cv.typ": cv-settings, header-data, my-name, load, get, visible, pub-markup, amount, year-of

// ---------------------------------------------------------------- shared frame

// Page, fonts, and headings for every application document. The header is the
// CV's, at the CV's 10pt, whatever the body size.
#let frame(title, font, fontsize, profile, body) = {
  let profile = if profile == none { load("profile") } else { profile }
  let settings = cv-settings(font, fontsize: fontsize)

  set document(title: title + ", " + my-name(profile), author: my-name(profile))
  set page(
    paper: "a4",
    margin: (x: 2.2cm, top: 2cm, bottom: 2.2cm),
    // Page numbers only on documents longer than one page.
    footer: context {
      let n = counter(page).final().first()
      if n > 1 { align(center, text(size: 0.8em)[#counter(page).display() / #n]) }
    },
  )
  show: doc => showrules(settings, setrules(settings, doc))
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

  {
    set text(size: 10pt)
    layout-header(header-data(profile), cv-settings(font))
  }
  v(0.4em)
  line(length: 100%, stroke: 0.6pt)
  v(0.8em)
  body
}

#let today = datetime.today().display("[day padding:none] [month repr:long] [year]")

// ---------------------------------------------------------------- letter

#let letter(
  recipient: none,      // e.g. [Prof. Dr. A. B., University of X]
  date: today,
  subject: none,        // bold line above the opening, e.g. [Application: Assistant Professor of ...]
  opening: none,        // e.g. [Dear Prof. Dr. B., dear members of the hiring committee,]
  closing: [Kind regards,],
  signature: none,      // e.g. image("signature.png", width: 5em)
  attachments: (),      // listed at the end, e.g. ("CV", "Key publications")
  font: sys.inputs.at("font", default: "libertinus"),
  fontsize: 11pt,
  profile: none,        // defaults to data/profile.yml
  body,
) = {
  let profile = if profile == none { load("profile") } else { profile }
  show: frame.with("Letter", font, fontsize, profile)

  grid(columns: (1fr, auto), column-gutter: 2em, recipient, date)
  v(1.2em)
  if subject != none { block(below: 1.2em, text(weight: "semibold", subject)) }
  if opening != none { opening; parbreak() }
  body
  parbreak()
  block(above: 1.5em, breakable: false, {
    closing
    if signature != none { block(above: 0.6em, below: 0.6em, signature) } else { v(1.5em) }
    (get(profile.name, "prefix"), my-name(profile)).filter(x => x != none).join(" ")
  })
  if attachments.len() > 0 {
    block(above: 2em, text(size: 0.85em)[Attachments: #attachments.join(", ")])
  }
}

// ---------------------------------------------------------------- other documents

// Concept, research statement, key publications, funding overview, ...
// Use == for sections and === for subsections.
#let attachment(
  title: none,
  font: sys.inputs.at("font", default: "libertinus"),
  fontsize: 11pt,
  profile: none,
  body,
) = {
  show: frame.with(if title != none { title } else { "Application" }, font, fontsize, profile)
  if title != none { align(center, block(below: 1.2em, text(size: 1.3em, weight: "semibold", title))) }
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

// ---------------------------------------------------------------- grants

// Table of grants from data/grants.yml, newest first.
// kinds: values of `kind` to include (research-grant, internal-grant, travel-grant,
// conference-funding, scholarship). total: print a sum row (only when all amounts are in one currency).
#let funding-table(kinds: ("research-grant", "internal-grant"), total: false) = {
  let gs = visible(load("grants")).filter(g => g.kind in kinds).sorted(key: g => g.date).rev()
  let roles = (pi: "Principal investigator", co-applicant: "Co-applicant")
  let rows = gs.map(g => (
    year-of(g.date),
    {
      text(weight: "semibold", g.name)
      let detail = get(g, "project_title", default: get(g, "purpose"))
      if detail != none { linebreak(); emph(detail) }
      if get(g, "role") != none { linebreak(); roles.at(g.role, default: g.role) }
    },
    if get(g, "amount") != none { amount(g.amount) + if get(g, "amount_note") != none { " " + g.amount_note } },
  ))
  let amounts = gs.map(g => get(g, "amount")).filter(a => a != none)
  let sum = if total and amounts.len() > 0 and amounts.all(a => a.currency == amounts.first().currency) {
    amount((value: amounts.map(a => a.value).sum(), currency: amounts.first().currency))
  }
  table(
    columns: (auto, 1fr, auto),
    stroke: none,
    inset: (x: 0pt, y: 0.45em),
    column-gutter: 1.2em,
    align: (left, left, right),
    table.hline(stroke: 0.6pt),
    table.header([*Year*], [*Grant*], [*Amount*]),
    table.hline(stroke: 0.4pt),
    ..rows.flatten(),
    ..if sum != none { (table.hline(stroke: 0.4pt), [], [*Total*], [*#sum*]) },
    table.hline(stroke: 0.6pt),
  )
}
