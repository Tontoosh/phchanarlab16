#!/usr/bin/env bash
# Runs in the Java 17 evidence job. Each revision starts with a clean source tree.
set -euo pipefail
lab=$1
out="$RUNNER_TEMP/evidence"
mkdir -p "$out"
{ java -version; mvn -version; } > "$out/versions.txt" 2>&1
revision() {
  local root
  root=$(mktemp -d)
  git -C "$GITHUB_WORKSPACE" archive "$1" | tar -x -C "$root"
  cd "$root"
}
measure() {
  local name=$1 expected=$2 code=0
  shift 2
  mvn -B "$@" > "$out/$name.txt" 2>&1 || code=$?
  if [[ $expected = ok ]]; then
    [[ $code = 0 ]] && grep -Fq 'BUILD SUCCESS' "$out/$name.txt" || { tail -50 "$out/$name.txt"; exit 1; }
  else
    [[ $code != 0 ]] && grep -Eq "$expected" "$out/$name.txt" || { tail -50 "$out/$name.txt"; exit 1; }
  fi
}
pit() {
  measure "$1" ok test-compile org.pitest:pitest-maven:mutationCoverage -DoutputFormats=HTML,XML
  grep -E 'Generated [0-9]+ mutations Killed [0-9]+' "$out/$1.txt"
  local xml
  xml=$(find target/pit-reports -type f -name mutations.xml -print -quit)
  test -n "$xml"
  cp "$xml" "$out/$1.xml"
}
if [[ $lab = 15 ]]; then
  revision b5caba5
  measure mvn-verify-start ok clean verify
  revision aa7501c
  measure mvn-verify-pr1 ok clean verify
  revision 01fe149
  measure pr2-1-checkstyle 'Checkstyle violations|checkstyle violations' clean verify
  grep -Eq '\[MethodName\]' "$out/pr2-1-checkstyle.txt"
  revision 4eae82f
  measure pr2-2-coverage 'lines covered ratio is 0.70, but expected minimum is 0.80' clean verify
  revision 427d03f
  measure pr2-3-green ok clean verify
else
  revision c74711c
  measure mvn-verify-start ok clean verify
  cp target/site/jacoco/jacoco.csv "$out/jacoco-start.csv"
  pit pit-start
  revision 1b1c380
  measure mvn-test-red 'Tests run: 38, Failures: 5, Errors: 0, Skipped: 0,' test
  revision 87d32b6
  measure mvn-verify-fixed ok clean verify
  cp target/site/jacoco/jacoco.csv "$out/jacoco-fixed.csv"
  pit pit-before
  revision 60ac262
  pit pit-after
fi
git clone -q --no-local "$GITHUB_WORKSPACE" "$RUNNER_TEMP/final-clone"
cd "$RUNNER_TEMP/final-clone"
git checkout -q "$FINAL_REF"
measure clean-clone-verify ok clean verify
