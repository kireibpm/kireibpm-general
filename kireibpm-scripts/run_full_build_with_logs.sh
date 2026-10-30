#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="${1:-/Users/u298389/kireibpm/kireibpm-org-clone}"
# Logi poza repo – build-logs/ w kireibpm-general jest w .gitignore i nie ma tam wracać.
LOG_DIR="${2:-/tmp/kireibpm-build-logs/$(date +%Y%m%d-%H%M%S)}"

mkdir -p "$LOG_DIR"

if ! JAVA_HOME="$(/usr/libexec/java_home -v 17 2>/dev/null)"; then
  echo "JDK 17 not found" >&2
  exit 1
fi
export JAVA_HOME
export PATH="$JAVA_HOME/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

SUMMARY_LOG="$LOG_DIR/04_build_summary.log"
: > "$SUMMARY_LOG"

log() {
  printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" | tee -a "$SUMMARY_LOG"
}

run_step() {
  local step_id="$1"
  local step_name="$2"
  local workdir="$3"
  shift 3

  local step_log="$LOG_DIR/${step_id}_${step_name}.log"
  log "START ${step_id} ${step_name}"
  (
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] cd $workdir"
    cd "$workdir"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
    "$@"
  ) 2>&1 | tee "$step_log"
  local status=${PIPESTATUS[0]}
  if [[ $status -ne 0 ]]; then
    log "FAIL ${step_id} ${step_name} exit=${status} log=${step_log}"
    exit "$status"
  fi
  log "OK ${step_id} ${step_name} log=${step_log}"
}

run_data_repository() {
  local workdir="$ROOT_DIR/kireibpm-data-repository"
  local primary_log="$LOG_DIR/14_data_repository.log"

  log "START 14 data_repository"
  (
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] cd $workdir"
    cd "$workdir"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ./mvnw clean install"
    ./mvnw clean install
  ) 2>&1 | tee "$primary_log"
  local status=${PIPESTATUS[0]}
  if [[ $status -eq 0 ]]; then
    log "OK 14 data_repository log=${primary_log}"
    return
  fi

  log "Primary data-repository build failed with exit=${status}; trying Apple Silicon fallback"
  local fallback_log="$LOG_DIR/14b_data_repository_fallback.log"
  (
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] cd $workdir"
    cd "$workdir"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] npm install"
    npm install
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] npm run typescript-compile"
    npm run typescript-compile
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] npm run package"
    npm run package
    mkdir -p target/dist
    zip -j target/dist/bonita-data-repository-1.0.0-linux-x64.zip target/binaries/bonita-data-repository-linux
    zip -j target/dist/bonita-data-repository-1.0.0-macos-x64.zip target/binaries/bonita-data-repository-macos
    zip -j target/dist/bonita-data-repository-1.0.0-win-x64.zip target/binaries/bonita-data-repository-win.exe
    /opt/homebrew/bin/mvn install:install-file -Dfile=pom.xml -DgroupId=org.bonitasoft.web -DartifactId=bonita-data-repository -Dversion=1.0.0 -Dpackaging=pom -DgeneratePom=false
    /opt/homebrew/bin/mvn install:install-file -Dfile=target/dist/bonita-data-repository-1.0.0-linux-x64.zip -DpomFile=pom.xml -Dclassifier=linux-x64 -Dpackaging=zip -DgeneratePom=false
    /opt/homebrew/bin/mvn install:install-file -Dfile=target/dist/bonita-data-repository-1.0.0-macos-x64.zip -DpomFile=pom.xml -Dclassifier=macos-x64 -Dpackaging=zip -DgeneratePom=false
    /opt/homebrew/bin/mvn install:install-file -Dfile=target/dist/bonita-data-repository-1.0.0-win-x64.zip -DpomFile=pom.xml -Dclassifier=win-x64 -Dpackaging=zip -DgeneratePom=false
  ) 2>&1 | tee "$fallback_log"
  status=${PIPESTATUS[0]}
  if [[ $status -ne 0 ]]; then
    log "FAIL 14 data_repository exit=${status} log=${fallback_log}"
    exit "$status"
  fi
  log "OK 14 data_repository fallback log=${fallback_log}"
}

run_step 05 engine "$ROOT_DIR/kireibpm-engine" ./gradlew build publishToMavenLocal --stacktrace
run_step 06 portal_js "$ROOT_DIR/kireibpm-portal-js" ./mvnw clean install
run_step 07 ui_designer_artifact_builder "$ROOT_DIR/kireibpm-ui-designer-artifact-builder" ./mvnw clean install
run_step 08 ui_designer "$ROOT_DIR/kireibpm-ui-designer" ./mvnw clean install
run_step 09 web_pages "$ROOT_DIR/kireibpm-web-pages" ./gradlew build publishToMavenLocal --stacktrace
run_step 10 application_directory "$ROOT_DIR/kireibpm-application-directory" ./mvnw clean install
run_step 11 user_application "$ROOT_DIR/kireibpm-user-application" ./mvnw clean install
run_step 12 admin_application "$ROOT_DIR/kireibpm-admin-application" ./mvnw -pl community clean install
run_step 13 super_admin_application "$ROOT_DIR/kireibpm-super-admin-application" ./mvnw clean install
run_step 14 distrib "$ROOT_DIR/kireibpm-distrib" ./mvnw clean install
run_step 15 distrib_docker "$ROOT_DIR/kireibpm-distrib/docker" ./build.sh -c --
run_data_repository
run_step 16 studio "$ROOT_DIR/kireibpm-studio" /opt/homebrew/bin/mvn -P 'default,it,!all-in-one' -DskipTests package

log "BUILD COMPLETE"