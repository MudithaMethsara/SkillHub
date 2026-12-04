#!/usr/bin/env bash
# Maven-free WAR build.  Usage:  ./build.sh /path/to/servlet-api.jar /path/to/taglibs-standard-impl.jar /path/to/taglibs-standard-spec.jar
# Defaults match Debian/Ubuntu packages (libservlet-api-java, libtaglibs-standard-*-java).
set -euo pipefail
SERVLET_API="${1:-/usr/share/java/servlet-api.jar}"
JSTL_IMPL="${2:-/usr/share/java/taglibs-standard-impl.jar}"
JSTL_SPEC="${3:-/usr/share/java/taglibs-standard-spec.jar}"

rm -rf build && mkdir -p build/war/WEB-INF/classes build/war/WEB-INF/lib
javac --release 8 -encoding UTF-8 -cp "$SERVLET_API" -d build/war/WEB-INF/classes $(find src/main/java -name '*.java')
cp -r src/main/webapp/* build/war/
cp "$JSTL_IMPL" "$JSTL_SPEC" build/war/WEB-INF/lib/
(cd build/war && jar cf ../skillhub.war .)
echo "Built build/skillhub.war"
