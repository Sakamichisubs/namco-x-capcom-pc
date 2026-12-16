# Third-party notices — REVIEW DRAFT

The original license texts remain in their respective directories. LICENSES/ contains copies of retained source notices. A credit or a link is not a substitute for complying with the applicable license. This is an inventory, not a statement that the full offline tool bundle has been cleared for redistribution.

## Source retained in the local review candidate

| Component | License / status | Official source |
|---|---|---|
| ps2-native-recomp (based on ps2-web-recomp by Samir Nuri) | MIT; retain original copyright and license, verify exact upstream revision | https://github.com/exoteric33/ps2-native-recomp |
| Rajdhani fonts | SIL OFL 1.1; keep accompanying OFL.txt | https://github.com/google/fonts/tree/main/ofl/rajdhani |
| xxHash | Check exact vendored header and LICENSE (BSD-2-Clause for library) | https://github.com/Cyan4973/xxHash |
| stb_truetype | Keep the complete upstream header and its embedded license | https://github.com/nothings/stb |
| Other upstream code and notices | Review original authors, including runtime/src/ipu/NOTICE | Original files / upstream revision |

## Dependencies originally supplied by the portable installer

Exact archive URLs and SHA-256 values from the local scripts are recorded in DEPENDENCIES.tsv. The local review copy does not bundle these downloads.

- LLVM-MinGW 20260908: includes multiple components and licenses, including GPL tools. A license and source inventory for the exact bundle is required before redistributing it.
- CMake 4.4.4: BSD-style license and bundled components; preserve all applicable notices if redistributed.
- Ninja 1.13.2: Apache-2.0; include applicable license and notices if redistributed.
- Python 3.13.16 (embeddable): Python and bundled-component licenses; retain the official notices.
- MinGit 2.56.0.2: GPL and other licenses; exact corresponding sources, patches and build metadata must be accounted for when applicable.
- BusyBox for Windows FRP-6075: GPL; exact corresponding source and license requirements must be addressed before bundling.
- SDL2 2.32.10: zlib license; obtain the exact version's notices.
- wgpu-native v29.0.1.1: MIT or Apache-2.0 for the project; inspect exact build's transitive dependency obligations and notices.
- DXC v1.9.2609: the upstream source uses University of Illinois/NCSA terms, but the official binary ZIP also contains LICENSE-MS.txt. The official binary redistribution grant and applicable file list have not been confirmed. The current upstream fetch script obtains this software directly from Microsoft; do not bundle the DLLs publicly until the applicable rights and conditions are confirmed.

For GPL/LGPL components, publishing a link to a project's home page alone is not a complete corresponding-source plan. Verify the applicable license and provide an appropriate method for the exact binaries. Do not make an unverified written source offer.

The project needs to preserve notices applicable to redistributed helper binaries and the files copied into the local installation. The private beta's license collection is not yet a complete public-release compliance package.

## Not included / rights pending

- Original game ISO, extracted assets and generated game binaries/code: users supply their own disc; these files stay local.
- TransGen English PPF and behonArt HD textures: user-supplied optional files; no redistribution claim.
- PCSX2 community PNACH patches: verify original authors and terms, or arrange direct retrieval/user-supplied patches as appropriate.
- Original artwork, game cover, logos and unverified icons: excluded from review candidate until provenance or rights permit redistribution. The software will need suitable original/authorized icons to replace required resource files.
