# maxulysse/certificate: Changelog

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/)
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## v1.0.0dev - [unreleased<!-- TODO nf-core: replace with date on release -->]

Initial release of maxulysse/certificate, created with the [nf-core](https://nf-co.re/) template.

### `Added`

- Add `--watermark` to print SPECIMEN across the certificates

### `Changed`

- Work directly on `main`, without a `dev` branch
- Test with Docker only in CI

### `Fixed`

- Print the watermark on the published SVG certificates too, not only on the PDF
- Stop when several participants would get the same certificate file, instead of keeping only one
- Accept names and texts with special characters, such as `O'Brien` or `Tom & Ann`
- Fix the `Signature` label in the attendance template
- Set the default branch to `main`, so `nextflow run maxulysse/certificate` finds the pipeline
- Remove `nextflow.preview.output`, so the pipeline starts on Nextflow 25.10 and later

### `Dependencies`

- Raise the minimum Nextflow version to 26.04.0
- Update the nf-core template to 4.2.2
- Use the `nf-core-utils` plugin 0.8.0 instead of the nf-core utils subworkflows

### `Deprecated`

### `Removed`

- Remove the branch protection and pipeline download workflows
