// Example cover letter with placeholder text. Real letters live outside this public repo.
// Preview: typst watch --root . --font-path fonts --ignore-system-fonts cv/examples/letter.typ
#import "../lib/letter.typ": letter

#show: letter.with(
  recipient: [Prof. Dr. Jane Doe \ University of Somewhere],
  subject: [Application for the position of Assistant Professor (Tenure Track)],
  opening: [Dear Prof. Dr. Doe, dear members of the hiring committee,],
  attachments: ("CV", "Key publications", "Research and teaching concept", "Third-party funding"),
)

#lorem(80)

#lorem(60) Links look like in the CV: #link("https://openesmdata.org")[openESM].

#lorem(70)

I would be very grateful for an invitation to discuss my application further.
