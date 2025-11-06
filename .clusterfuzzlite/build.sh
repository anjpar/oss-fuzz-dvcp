#!/bin/bash -euxo pipefail
# $SRC is /src ; $OUT is where fuzz targets must be placed

cd "$SRC"

# Fetch DVCP (target under test)
if [[ ! -d dvcp ]]; then
  git clone https://github.com/hardik05/Damn_Vulnerable_C_Program.git dvcp
fi
cd dvcp

# 1) Build DVCP and place it into $OUT (runtime working dir is /out)
$CC $CFLAGS -O1 -g -fsanitize=address,undefined -fno-omit-frame-pointer \
    dvcp.c -o "$OUT/dvcp"

# 2) Minimal libFuzzer harness
cat > dvcp_fuzz.c <<'EOF'
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>

int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
  // Write fuzzer input next to the fuzzer binary (/out at runtime)
  FILE *f = fopen("input.bin", "wb");
  if (!f) return 0;
  fwrite(data, 1, size, f);
  fclose(f);

  // Call the target. At runtime the fuzzer's CWD is /out, so /out/dvcp exists.
  (void)system("/out/dvcp input.bin");
  return 0;
}
EOF

# 3) Build the fuzzer into $OUT (libFuzzer runtime is provided)
$CC $CFLAGS -O1 -g -fsanitize=address,undefined -fno-omit-frame-pointer \
    dvcp_fuzz.c -o "$OUT/dvcp_fuzz" $LIB_FUZZING_ENGINE
