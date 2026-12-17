//
// Subworkflow with functionality specific to the maxulysse/certificate pipeline
//

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    IMPORT FUNCTIONS
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

include { checkCondaChannels   } from 'plugin/nf-core-utils'
include { checkConfigProvided  } from 'plugin/nf-core-utils'
include { checkProfileProvided } from 'plugin/nf-core-utils'
include { completionEmail      } from 'plugin/nf-core-utils'
include { completionSummary    } from 'plugin/nf-core-utils'
include { dumpParametersToJSON } from 'plugin/nf-core-utils'
include { getWorkflowVersion   } from 'plugin/nf-core-utils'

include { paramsHelp           } from 'plugin/nf-schema'
include { paramsSummaryLog     } from 'plugin/nf-schema'
include { paramsSummaryMap     } from 'plugin/nf-schema'
include { samplesheetToList    } from 'plugin/nf-schema'
include { validateParameters   } from 'plugin/nf-schema'

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    SUBWORKFLOW TO INITIALISE PIPELINE
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

workflow PIPELINE_INITIALISATION {
    take:
    version           // boolean: Display version and exit
    validate_params   // boolean: Boolean whether to validate parameters against the schema at runtime
    monochrome_logs   // boolean: Do not use coloured log outputs
    nextflow_cli_args //   array: List of positional nextflow CLI args
    pipeline_params   //     map: All pipeline parameters, saved to a JSON file
    outdir            //  string: The output directory where the results will be saved
    input             //  string: Path to input samplesheet
    watermark         // boolean: Print SPECIMEN across the certificates
    help              // boolean: Display help message and exit
    help_full         // boolean: Show the full help message
    show_hidden       // boolean: Show hidden parameters in the help message

    main:
    // Print workflow version and exit on --version
    if (version) {
        log.info("${workflow.manifest.name} ${getWorkflowVersion()}")
        System.exit(0)
    }

    // Print help message and exit on --help or --help_full
    if (help || help_full) {
        log.info(
            paramsHelp(
                [
                    command: "nextflow run ${workflow.manifest.name} -profile <docker/singularity/.../institute> --input samplesheet.csv --outdir <OUTDIR>",
                    showHidden: show_hidden,
                    fullHelp: help_full,
                ],
                (help instanceof String && help != "true") ? help : "",
            )
        )
        System.exit(0)
    }

    // Dump pipeline parameters to a JSON file
    if (outdir) {
        dumpParametersToJSON(outdir, pipeline_params)
    }

    // When running with Conda, warn if channels have not been set-up appropriately
    if (workflow.profile.tokenize(',').intersect(['conda', 'mamba']).size() >= 1) {
        checkCondaChannels()
    }

    // Check config provided to the pipeline
    checkConfigProvided()
    checkProfileProvided(nextflow_cli_args, monochrome_logs)

    // Print the parameters that differ from the defaults, then validate them
    log.info(paramsSummaryLog(workflow))
    if (validate_params) {
        validateParameters()
    }

    // Create channel from input file provided through params.input
    ch_samplesheet = channel.fromList(readSamplesheet(input))
        .map { meta, certificate ->
            fillCertificate(meta, certificate, outdir, watermark)
        }

    emit:
    samplesheet = ch_samplesheet
}

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    SUBWORKFLOW FOR PIPELINE COMPLETION
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

workflow PIPELINE_COMPLETION {
    take:
    email           //  string: email address
    email_on_fail   //  string: email address sent on pipeline failure
    plaintext_email // boolean: Send plain-text email instead of HTML
    outdir          //    path: Path to output directory where results will be published
    monochrome_logs // boolean: Disable ANSI colour codes in log output

    main:
    summary_params = paramsSummaryMap(workflow, parameters_schema: "nextflow_schema.json")

    //
    // Completion email and summary
    //
    workflow.onComplete {
        if (email || email_on_fail) {
            completionEmail(
                summary_params,
                email,
                email_on_fail,
                plaintext_email,
                outdir,
                monochrome_logs,
                [],
            )
        }

        completionSummary(monochrome_logs)
    }

    workflow.onError {
        log.error("Pipeline failed. Please refer to troubleshooting docs for common issues: https://nf-co.re/docs/running/troubleshooting")
    }
}

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    FUNCTIONS
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

// Read the samplesheet, and give each participant an id that is safe to use as a file name
def readSamplesheet(input) {
    def participants = samplesheetToList(input, "${projectDir}/assets/schema_input.json").collect { meta, certificate ->
        [meta + [name: meta.id, id: meta.id.replaceAll(/[^\p{L}\p{M}\p{N}._-]/, '')], certificate]
    }

    def unnamed = participants.findAll { meta, _certificate -> !meta.id }.collect { meta, _certificate -> meta.name }
    if (unnamed) {
        error("Participant names need at least one letter or digit: ${unnamed.join(', ')}")
    }

    def duplicates = participants.groupBy { meta, _certificate -> meta.id }.findAll { _id, rows -> rows.size() > 1 }
    if (duplicates) {
        def names = duplicates.collect { id, rows -> "  ${id}.pdf: ${rows.collect { meta, _certificate -> meta.name }.join(', ')}" }
        error("Several participants would get the same certificate file, make their names unique in the samplesheet:\n${names.join('\n')}")
    }

    return participants
}

// Fill in the certificate template for a participant, in the output directory
def fillCertificate(meta, certificate, outdir, watermark) {
    def content = file(certificate, checkIfExists: true).text
        .replace('Participant_Name', escapeXml(meta.name))
        .replace('TEXT_LINE1', escapeXml(meta.text_line1))
        .replace('TEXT_LINE2', escapeXml(meta.text_line2))
        .replace('TEXT_LINE3', escapeXml(meta.text_line3))
        .replace('PLACE_DATE', escapeXml(meta.place_date))
        .replace('Signature_To_Replace', escapeXml(meta.signature))

    file("${outdir}/svg").mkdirs()
    def svg = file("${outdir}/svg/${meta.id}.svg")
    svg.text = watermark ? addWatermark(content, certificate) : content

    return [meta, svg]
}

// Print SPECIMEN across an SVG, as a pattern so it covers the whole page whatever the template size
def addWatermark(content, certificate) {
    def end = content.lastIndexOf('</svg>')
    if (end < 0) {
        error("Cannot add the watermark, no closing </svg> tag in ${certificate}")
    }
    def specimen = '<defs><pattern id="specimen" width="240" height="120" patternUnits="userSpaceOnUse" patternTransform="rotate(-35)"><text x="120" y="60" font-size="40" font-family="sans-serif" text-anchor="middle" fill="red" fill-opacity="0.4">SPECIMEN</text></pattern></defs><rect width="100%" height="100%" fill="url(#specimen)"/>'
    return content.substring(0, end) + specimen + content.substring(end)
}

// Escape the characters that have a meaning in XML
def escapeXml(text) {
    return text.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;').replace('"', '&quot;').replace("'", '&apos;')
}
