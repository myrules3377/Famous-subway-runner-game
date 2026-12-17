# Phase 3.5 — Photo-to-3D Playable Runner

## Product target
A player selects a normal, fully clothed photo of themselves or a person they have permission to use. The photo is processed locally on the Android device. The result is a 3D runner asset that can be previewed, saved, and animated with Subway Nexus run, jump, and slide animations. No photo is sent to an AI API or remote inference server.

## Work committed so far
- Godot AI model service checks a remote manifest.
- Model package download is HTTPS-only and verifies SHA-256 before accepting a file.
- Model activation requires explicit verified commercial-use permission and a compatible Godot Android runtime declaration.
- The manifest remains disabled until those checks are satisfied.
- The AI Runner Studio entry and status panel are present in the game menu.
- CI includes automated tests for model-license and secure-download gates.

## Model research and decision (18 December 2026)
### Leading candidate: Meta SAM 3D Body
Official source: https://github.com/facebookresearch/sam-3d-body
- Reconstructs a full-body 3D human mesh from one image and predicts pose/shape parameters.
- Official code and checkpoints use Meta's SAM License. The license is royalty-free and allows use, modification and redistribution subject to its conditions; a copy must accompany redistributed materials.
- Checkpoint access is gated on Hugging Face and requires an access request/authentication.
- Official installation currently documents a Python 3.11 + PyTorch + Detectron2 stack, not an Android/Godot mobile runtime.
- The published backbone is very large (840M or 631M parameters). No verified Android-ready ONNX/TFLite/Godot runtime is supplied by the official project.

### Rejected as the default commercial model
- ECON: its official code and model are limited to non-commercial scientific research; commercial licensing requires a separate permission.
- PIFuHD: CC BY-NC 4.0, so not suitable as the default for a commercial game.
- Hunyuan3D-1: its published license is non-commercial.
- PSHuman: its public implementation documents a very high VRAM requirement and needs a separate full license/runtime review.
- SMPL family: model assets have their own access and licensing conditions; do not bundle without separate approval.

### Engineering decision
SAM 3D Body is the strongest research candidate so far, but it is **not yet approved for Android integration**. Its model checkpoint access, SAM License obligations, MHR assets, all third-party dependencies, and redistribution terms must be checked individually. More importantly, the official inference stack is a desktop Python/PyTorch stack. It must not be represented as a working on-device Android library until a real mobile runtime is built and benchmarked.

Do not replace the disabled manifest with guessed URLs, fabricated hashes, or a false `ready` status. No checkpoint is currently distributed by this repository.

## Required implementation stages
1. Obtain and archive the exact official licenses and dependency notices for the chosen checkpoint and MHR asset.
2. Build a reproducible model conversion/export experiment. Verify numerical parity against the official reference outputs.
3. Create a native Android inference adapter or another genuinely on-device runtime. No cloud inference.
4. Add Android system photo picker integration. Do not request broad photo-library access if the system picker can be used.
5. Run local preprocessing and inference; produce a documented mesh/rig output format.
6. Convert/retarget the output to a Godot-compatible skinned character (GLB/glTF or a documented runtime mesh pipeline).
7. Add preview, accept/retry, local save, and delete-photo/delete-avatar controls.
8. Test on real Android devices, including memory pressure, thermal throttling, unsupported devices, and offline operation.

## Privacy and consent
- The original photo stays on the device and is not uploaded.
- Process only photos the player owns or has permission to use.
- Show a clear confirmation before saving a generated avatar.
- Provide delete controls for both source photo and generated avatar.
- Do not keep source photos after the user leaves the creation flow unless they explicitly choose to save them.

## Honest status
The model downloader foundation and UI are implemented. Actual photo-to-3D inference, Android photo picker, mesh generation, rigging, and physical-device validation are **not complete**. This phase must remain open until the complete workflow works on an Android phone.
