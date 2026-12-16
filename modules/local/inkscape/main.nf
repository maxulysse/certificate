// Process to convert SVG to PDF
process INKSCAPE {
    tag "${meta.id}"
    container 'docker.io/linuxserver/inkscape:1.4-r0-ls36'

    input:
    tuple val(meta), path(svg)
    val watermark

    output:
    tuple val(meta), path("${meta.id}.pdf"), emit: pdf
    tuple val("${task.process}"), val('inkscape'), eval('inkscape --version | sed "s/.*Inkscape \\([0-9]\\+\\.[0-9]\\+\\(\\.[0-9]\\+\\)\\?\\).*/\\1/"'), topic: versions

    script:
    // SVG pattern, so it covers the whole page whatever the template size
    def specimen = '<defs><pattern id="specimen" width="240" height="120" patternUnits="userSpaceOnUse" patternTransform="rotate(-35)"><text x="120" y="60" font-size="40" font-family="sans-serif" text-anchor="middle" fill="red" fill-opacity="0.4">SPECIMEN</text></pattern></defs><rect width="100%" height="100%" fill="url(#specimen)"/>'
    def add_watermark = watermark ? "sed 's|</svg>|${specimen}</svg>|' ${svg} > watermarked.svg" : ''
    def input_svg = watermark ? 'watermarked.svg' : svg
    """
    ${add_watermark}
    inkscape ${input_svg} --export-filename=${meta.id}.pdf
    """
}
