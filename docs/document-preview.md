# Document preview in the details pane

Selecting a document shows its opening lines where pictures and PDFs show
themselves, instead of only the file's icon and facts. The text is read in
the background, so moving through a folder does not wait for a converter.

Supported documents:

| Type | Read with |
| --- | --- |
| DOCX, DOCM | `docx2txt`, `pandoc` as a fallback |
| DOC | `antiword`, `catdoc` as a fallback |
| ODT, RTF, EPUB, FB2 | `pandoc` |
| XLSX, XLSM | the helper's own ZIP/XML reader, `pandoc` as a fallback |
| XLS | `xls2csv` |
| PPTX, PPTM | the helper's own slide reader, `pandoc` as a fallback |
| PPT | `catppt` |
| ODS, ODP, FODT, FODS, FODP | the helper's own OpenDocument reader |

PDFs keep their rendered first page rather than switching to text. A type
without an extractor (Pages, Numbers, Keynote, for example) keeps its icon.

The helper is `bin/folio-doc-preview`, installed to
`~/.local/bin/folio-doc-preview` by `bin/install-paperless-local`. Folio
finds it through `FOLIO_DOC_PREVIEW`, then `PATH`, then that path. Missing
tools simply mean no text for that type.

On Arch install the extractors with:

```sh
sudo pacman -S docx2txt antiword catdoc pandoc
```

The helper prints at most 120 lines or 14,000 characters, gives each
converter 8 seconds, reads no stdin and has no terminal, so an encrypted
document cannot prompt for a password. Anything it cannot read leaves the
normal icon in place.
