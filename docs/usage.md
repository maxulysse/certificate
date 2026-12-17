# maxulysse/certificate: Usage

Run `nextflow run maxulysse/certificate --help` for the list of parameters.

## Samplesheet input

`--input` is a CSV file with a header row and one participant per row:

```csv title="samplesheet.csv"
name,certificate,place_date,signature,text_line1,text_line2,text_line3
Ada Lovelace,https://raw.githubusercontent.com/maxulysse/certificate/main/assets/certificate_attendance.svg,"Barcelona, March 24th-26th 2025",Maxime Garcia,nf-core/hackathon,Three days of coding,
Siobhan O'Brien,https://raw.githubusercontent.com/maxulysse/certificate/main/assets/certificate_attendance.svg,"Barcelona, March 24th-26th 2025",Maxime Garcia,nf-core/hackathon,Three days of coding,
```

| Column        | Required | Description                                                        |
| ------------- | -------- | ------------------------------------------------------------------ |
| `name`        | Yes      | Participant, also used for the [file name](output.md#certificates) |
| `certificate` | Yes      | Path or URL of the SVG template, without spaces                    |
| `place_date`  | Yes      | Place and date                                                     |
| `signature`   | Yes      | Name of the signatory                                              |
| `text_line1`  | No       | First line of text, such as the event                              |
| `text_line2`  | No       | Second line of text                                                |
| `text_line3`  | No       | Third line of text                                                 |

- Quote values that contain a comma.
- Values cannot be only a number: write `March 2025`, not `2025`.
- Names must be unique: add a middle initial, for example.

Start from the [example samplesheet](../assets/samplesheet.csv).

## Using your own template

The [default template](../assets/certificate_attendance.svg) is a certificate of attendance. To use your own, put these texts in an SVG file, and its path in the `certificate` column:

| Text in the template   | Replaced by  |
| ---------------------- | ------------ |
| `Participant_Name`     | `name`       |
| `TEXT_LINE1`           | `text_line1` |
| `TEXT_LINE2`           | `text_line2` |
| `TEXT_LINE3`           | `text_line3` |
| `PLACE_DATE`           | `place_date` |
| `Signature_To_Replace` | `signature`  |

Use Noto Sans or Noto Serif for these texts, the container has no other text fonts. Convert the other texts to paths (_Path > Object to Path_ in Inkscape).

## Watermark

`--watermark` prints SPECIMEN across the SVG and PDF certificates, for drafts and examples.

## Running the pipeline

```bash
nextflow run maxulysse/certificate -profile docker --input samplesheet.csv --outdir results
```

- `-profile`: `docker`, `singularity`, `apptainer`, `podman`, `charliecloud`, `shifter` or an [institutional profile](https://github.com/nf-core/configs#documentation). Conda is not supported. Use `-profile test,docker` to try the pipeline.
- `-r`: version to run, from the [releases page](https://github.com/maxulysse/certificate/releases).
- `-resume`: continue a previous run.
- `-params-file`: read the parameters from a YAML or JSON file. Do not set parameters with `-c`.

See the [nf-core docs](https://nf-co.re/docs/running/run-pipelines) to configure resources, containers and profiles.
