# maxulysse/certificate: Output

All paths are relative to `--outdir`.

## Certificates

- `pdf/<name>.pdf`: certificate
- `svg/<name>.svg`: filled in template

File names keep only the letters, digits, `.`, `_` and `-` of the name: Siobhan O'Brien gets `SiobhanOBrien.pdf`. The certificate shows the full name.

## Pipeline information

In `pipeline_info/`:

- `certificate_software_versions.yml`: software versions
- `params_<date>.json`: parameters of the run
- `execution_report_<date>.html`, `execution_timeline_<date>.html`, `execution_trace_<date>.txt`, `pipeline_dag_<date>.html`: [Nextflow reports](https://www.nextflow.io/docs/latest/reports.html)
- `pipeline_report.html`, `pipeline_report.txt`: summary of the run, with `--email` or `--email_on_fail`
