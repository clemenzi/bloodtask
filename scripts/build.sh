#!/bin/sh
set -eu

cd "$(dirname "$0")/.."

blood_bin=${BLOOD:-blood}
if ! command -v "$blood_bin" >/dev/null 2>&1; then
    blood_bin="$HOME/.blood/bin/blood"
fi

mkdir -p build
"$blood_bin" build -o build/bloodtask

app=build/BloodTask.app
mkdir -p "$app/Contents/MacOS"
cp build/bloodtask "$app/Contents/MacOS/BloodTask.new"
mv -f "$app/Contents/MacOS/BloodTask.new" "$app/Contents/MacOS/BloodTask"
cp assets/Info.plist "$app/Contents/Info.plist"

printf 'Built %s\n' "$app"
