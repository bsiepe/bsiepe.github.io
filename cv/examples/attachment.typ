// Example application document with placeholder text: sections, citations of own
// publications, key publications, and funding and teaching tables, all read from data/.
// Preview: typst watch --root . --font-path fonts --ignore-system-fonts cv/examples/attachment.typ
#import "../lib/letter.typ": attachment, pubcite, key-publications, funding-table, teaching-table

#show: attachment.with(title: "Research and Teaching Concept")

== Research

#lorem(50) #pubcite("siepe-openesm")#footnote[A footnote, e.g. on attached articles.]

=== Open research software

#lorem(60) #pubcite("siepe-dynamic-network-features-treatment-selection", "siepe-simulation-studies-template", prefix: "see, e.g.,").

== Teaching

#teaching-table(notes: ("Research Methods and Evaluation II": [Student tutor]))

_Note._ #lorem(25)

#pagebreak()

== Key publications

#key-publications(
  (id: "siepe-simulation-studies-template", note: [One sentence on why this paper matters for the position.]),
  (id: "siepe-dynamic-network-features-treatment-selection", note: [#lorem(20)]),
  (id: "siepe-openesm"),
)

== Third-party funding

=== Research grants

#funding-table(
  total: true,
  rename: ("DFG Individual Research Grant": "DFG Sachbeihilfe (Eigene Stelle)"),
  notes: ("DFG Individual Research Grant": [Progress: awarded 07/2026, not yet started.]),
)

=== Travel grants and scholarships

#funding-table(kinds: ("travel-grant", "conference-funding", "scholarship"))
