// Writes the agent skills discovery index, and the files it lists, to a directory served as
// /.well-known/agent-skills/. A skill of one file is published as that file, others as a zip.
//
// Usage, from the root of this repository: groovy scripts/WellKnown.groovy <skills checkout> [directory]
// The directory is replaced. It is assets/.well-known/agent-skills by default. Tested with Groovy 6.
//
// Publish a flowlogix/skills checkout next to this one, then commit the result:
//   groovy scripts/WellKnown.groovy ../skills
//
// See what it would publish:
//   groovy scripts/WellKnown.groovy ../skills /tmp/agent-skills
//   jq . /tmp/agent-skills/index.json

import groovy.json.JsonOutput
import module java.base

def out = new File(args.length > 1 ? args[1] : 'assets/.well-known/agent-skills')
out.deleteDir()
def skills = new File(args[0], 'plugins').listFiles()
        .collectMany { new File(it, 'skills').listFiles()?.toList() ?: [] }
        .findAll { new File(it, 'SKILL.md').exists() }.sort { it.name }.collect { skill ->
    def files = []
    skill.traverse(type: groovy.io.FileType.FILES, excludeNameFilter: ~/\..*/) { files << it }
    files = files.findAll { !skill.toPath().relativize(it.toPath()).startsWith('evals') }.sort()
    boolean single = files.size() == 1
    def target = new File(out, single ? "${skill.name}/SKILL.md" : "${skill.name}.zip")
    target.parentFile.mkdirs()
    target.bytes = single ? files[0].bytes : zip(skill, files)
    [name       : skill.name, type: single ? 'skill-md' : 'archive',
     description: new File(skill, 'SKILL.md').readLines().find { it.startsWith('description: ') } - 'description: ',
     url        : "/.well-known/agent-skills/${out.toPath().relativize(target.toPath())}",
     digest     : "sha256:${target.bytes.digest('SHA-256')}"]
}
new File(out, 'index.json').text = JsonOutput.prettyPrint(JsonOutput.toJson(
        ['$schema': 'https://schemas.agentskills.io/discovery/0.2.0/schema.json', skills: skills])) + '\n'

// The same files always give the same zip. Compressed data could differ between Java versions
byte[] zip(File skill, List<File> files) {
    def bytes = new ByteArrayOutputStream()
    new ZipOutputStream(bytes).withCloseable { zip ->
        zip.level = Deflater.NO_COMPRESSION
        files.each {
            zip.putNextEntry(new ZipEntry(skill.toPath().relativize(it.toPath()).toString()).tap {
                timeLocal = LocalDateTime.of(2000, 1, 1, 0, 0)
            })
            zip << it.bytes
        }
    }
    bytes.toByteArray()
}
