#!/bin/sh
# Runs Compare.java with ICU4J 79.1. The first run downloads ICU4J from Maven
# Central into scripts/compare/icu4j/lib/. Each run checks its SHA-256.
#
#   scripts/compare/icu4j/run.sh --check
#   scripts/compare/icu4j/run.sh --dictionaries data/icu-79.1
#   scripts/compare/icu4j/run.sh < strings.txt > answers.txt
#
# It needs Java 17 or later: the command `java`, or the one JAVA_HOME names. On
# Windows, run it from Git Bash.
set -eu

here=$(dirname "$0")
jar=$here/lib/icu4j-79.1.jar
if [ ! -f "$jar" ]; then
	mkdir -p "$here/lib"
	curl --fail --silent --show-error --location --output "$jar.part" \
		https://repo.maven.apache.org/maven2/com/ibm/icu/icu4j/79.1/icu4j-79.1.jar
	mv "$jar.part" "$jar"
fi
echo "28b292e60d0d00c496bae88a15b2615f89f781be13670aeac9dc90f189570e07  $jar" | sha256sum --check --quiet - >&2

java=java
if [ -n "${JAVA_HOME:-}" ]; then java=$JAVA_HOME/bin/java; fi
exec "$java" -Dfile.encoding=UTF-8 -cp "$jar" "$here/Compare.java" "$@"
