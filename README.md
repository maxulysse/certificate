# maxulysse/certificate

[![Open in GitHub Codespaces](https://img.shields.io/badge/Open_In_GitHub_Codespaces-black?labelColor=grey&logo=github)](https://github.com/codespaces/new/maxulysse/certificate)
[![GitHub Actions CI Status](https://github.com/maxulysse/certificate/actions/workflows/nf-test.yml/badge.svg)](https://github.com/maxulysse/certificate/actions/workflows/nf-test.yml)
[![GitHub Actions Linting Status](https://github.com/maxulysse/certificate/actions/workflows/linting.yml/badge.svg)](https://github.com/maxulysse/certificate/actions/workflows/linting.yml)
[![nf-test](https://img.shields.io/badge/unit_tests-nf--test-337ab7.svg)](https://www.nf-test.com)

[![Nextflow](https://img.shields.io/badge/version-%E2%89%A526.04.0-green?style=flat&logo=nextflow&logoColor=white&color=%230DC09D&link=https%3A%2F%2Fnextflow.io)](https://www.nextflow.io/)
[![nf-core template version](https://img.shields.io/badge/nf--core_template-4.2.2-green?style=flat&logo=nfcore&logoColor=white&color=%2324B064&link=https%3A%2F%2Fnf-co.re)](https://github.com/nf-core/tools/releases/tag/4.2.2)
[![run with docker](https://img.shields.io/badge/run%20with-docker-0db7ed?labelColor=000000&logo=docker)](https://www.docker.com/)
[![run with singularity](https://img.shields.io/badge/run%20with-singularity-1d355c.svg?labelColor=000000)](https://sylabs.io/docs/)
[![Launch on Seqera Platform](https://img.shields.io/badge/Launch%20%F0%9F%9A%80-Seqera%20Platform-%234256e7)](https://cloud.seqera.io/launch?pipeline=https://github.com/maxulysse/certificate)

## Introduction

**maxulysse/certificate** makes PDF certificates for the participants of an event.

For each participant in a samplesheet, it:

1. Fills in an SVG template
2. Converts it to PDF with [Inkscape](https://inkscape.org/)

## Usage

> [!NOTE]
> New to Nextflow and nf-core? [Set up Nextflow](https://nf-co.re/docs/get_started/environment_setup/overview), then [test your setup](https://nf-co.re/docs/get_started/run-your-first-pipeline) with `-profile test`.

Prepare a samplesheet with one participant per row:

```csv title="samplesheet.csv"
name,certificate,place_date,signature,text_line1,text_line2,text_line3
Ada Lovelace,https://raw.githubusercontent.com/maxulysse/certificate/main/assets/certificate_attendance.svg,"Barcelona, March 24th-26th 2025",Maxime Garcia,nf-core/hackathon,Three days of coding,
Siobhan O'Brien,https://raw.githubusercontent.com/maxulysse/certificate/main/assets/certificate_attendance.svg,"Barcelona, March 24th-26th 2025",Maxime Garcia,nf-core/hackathon,Three days of coding,
```

Run the pipeline:

```bash
nextflow run maxulysse/certificate \
   -profile <docker/singularity/.../institute> \
   --input samplesheet.csv \
   --outdir <OUTDIR>
```

The certificates are in `<OUTDIR>/pdf/`.

See the docs for the [samplesheet and options](docs/usage.md), [your own template](docs/usage.md#using-your-own-template) and the [output](docs/output.md).

## Credits

Written by [Maxime U Garcia](https://github.com/maxulysse).

## Contributions and Support

See the [contributing guidelines](docs/CONTRIBUTING.md).

## Citations

The tools used by the pipeline are listed in [`CITATIONS.md`](CITATIONS.md).

This pipeline uses code and infrastructure developed and maintained by the [nf-core](https://nf-co.re) community, reused here under the [MIT license](https://github.com/nf-core/tools/blob/main/LICENSE).

> **The nf-core framework for community-curated bioinformatics pipelines.**
>
> Philip Ewels, Alexander Peltzer, Sven Fillinger, Harshil Patel, Johannes Alneberg, Andreas Wilm, Maxime Ulysse Garcia, Paolo Di Tommaso & Sven Nahnsen.
>
> _Nat Biotechnol._ 2020 Feb 13. doi: [10.1038/s41587-020-0439-x](https://dx.doi.org/10.1038/s41587-020-0439-x).
