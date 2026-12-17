# maxulysse/certificate: Changelog

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/)
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## v1.0.0dev - [unreleased<!-- TODO nf-core: replace with date on release -->]

Initial release of maxulysse/certificate, created with the [nf-core](https://nf-co.re/) template.

### `Added`

- Add `--watermark` to print SPECIMEN across the certificates

### `Changed`

- Work directly on `main`
- Test with Docker only

### `Fixed`

- Watermark the SVG certificates too
- Stop on duplicated participant names
- Support special characters in names and texts
- Fix the `Signature` label in the attendance template

### `Dependencies`

- Nextflow 26.04.0 or later
- nf-core template 4.2.2
- `nf-core-utils` plugin 0.8.0
