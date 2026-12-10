{items: [.results[] | {
  id: (.id | tostring),
  name: .title,
  icon: "file",
  subtitle: ([.created, .original_file_name] | map(select(. != null and . != "")) | join(" · ")),
  details: ([
    ["Created", (.created // "")],
    ["File", (.original_file_name // "")],
    ["ASN", ((.archive_serial_number // "") | tostring)]
  ] | map(select(.[1] != ""))),
  open: {run: ["./open", (.id | tostring)]}
}]}
