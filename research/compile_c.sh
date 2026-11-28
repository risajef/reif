#!/bin/bash
set -euo pipefail

eiffel_source=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../Src" && pwd)
finish_freezing="${ISE_EIFFEL:?Set ISE_EIFFEL}/studio/spec/${ISE_PLATFORM:?Set ISE_PLATFORM}/bin/finish_freezing"
libraries=(
    C_library/libpng
    C_library/zlib
    library/cURL/Clib
    library/net/Clib
    library/vision2/Clib
    framework/dotnet/il_emitter/Clib
    framework/auto_test/Clib
    library/mysql/Clib
)
for library in "${libraries[@]}"; do
    (cd "$eiffel_source/$library" && "$finish_freezing" -library)
done
cp -p "$ISE_EIFFEL/library/vision2/spec/$ISE_PLATFORM/lib/gtk3_eiffel.o" \
    "$eiffel_source/library/vision2/spec/$ISE_PLATFORM/lib/"
cd "$eiffel_source/C"
./quick_configure
