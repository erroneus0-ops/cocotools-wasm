# toolshed WASM Build Report

**Built:** 2026-12-30 00:36 UTC
**Toolshed:** emcc_workflow/toolshed-2.7.0
**WASM size:** 132964 bytes

## Smoke Test Output
```
1. dskini...
   rc: 0 OK
   size: 161280 OK
2. Writing test binary...
   written: 13 bytes OK
3. copy...
   rc: 0 OK
4. dir...
   rc: 0 OK
   directory:
    name,ext,type,ascii,first_granule,last_sector_bytes
    HELLO,BIN,2,0,34,13
   DECB PASS -- dskini + copy + dir all working
5. cecb bulkerase...
Skipping /test.cas, not WAV file.
   rc: 0 OK
6. cecb copy (ts_cecb_run)...
   rc: 0 OK
7. cecb dir...
   rc: 0 OK
   directory:
    Directory of: /test.cas
      HELLO    2 ($02) B ($00)
   CECB PASS -- bulkerase + copy (ts_cecb_run) + dir all working
8. cecb copy contents...
   rc: 0 OK
   CECB CONTENTS PASS -- all 200 bytes present

PASS -- toolshed WASM DECB and CECB paths both working
```
