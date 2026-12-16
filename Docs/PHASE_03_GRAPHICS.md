# Phase 03 — Next-Generation Graphics Foundation

## Runtime systems
- GraphicsQualityController: target frame rate, safe quality-level selection and optional conservative adaptive quality sampling.
- EnvironmentLightingController: normalized day cycle, directional light color/intensity, ambient tint and exponential fog.
- SurfaceMaterialController: per-renderer tint/emission through MaterialPropertyBlock, avoiding material instances.
- RunnerVisualEffects: optional particle hooks for running dust, jump, slide, rail grind and impact.
- CameraMotionEffects: smooth, clamped field-of-view response for speed and impact feedback.

## Unity scene integration
1. Add GraphicsQualityController to the persistent bootstrap or a scene-level graphics manager.
2. Add EnvironmentLightingController to an environment root and assign the directional sun.
3. Add SurfaceMaterialController only to renderers whose shader exposes the configured color/emission properties. URP Lit commonly uses _BaseColor and _EmissionColor.
4. Assign pre-authored, low-overdraw particle systems to RunnerVisualEffects.
5. Add CameraMotionEffects to the gameplay camera. Call SetSpeed01 from the runner speed ratio and AddImpactKick on a non-fatal impact.

## Visual authoring targets
- URP Lit materials with PBR metallic/smoothness maps for trains, rails and wet surfaces.
- Shader Graph effects for restrained neon accents, animated emissive signage and puddle response.
- Baked lighting for static station geometry; realtime shadows reserved for the player, trains and key moving props.
- Fog and post-processing volumes tuned per environment, with a lower-cost mobile profile.
- Particle effects use pooled systems, short lifetimes and restrained overdraw.

## Mobile performance policy
- Keep a stable 60 FPS target where device capability allows; quality tiers must offer 30 FPS fallback.
- Prefer shared materials, MaterialPropertyBlock, baked lighting, LODs, occlusion culling and GPU instancing.
- Avoid full-screen transparent layers, excessive bloom, high-cost realtime reflections and too many shadow-casting lights.
- Adaptive quality is opt-in and changes only after repeated samples to avoid oscillation.

## Verification checklist
1. Open with Unity 6.0.58f1 and allow URP packages to resolve.
2. Compile runtime and editor assemblies.
3. Add each controller to a test scene and verify missing optional references are safe.
4. Confirm shader property names on each assigned material.
5. Profile low, medium and high quality tiers on target Android hardware.
6. Verify visual effects and camera FOV changes remain subtle and preserve player readability.

## Scope boundary
These scripts are reusable graphics foundations. They do not claim that final Shader Graph assets, production environment art, authored particle prefabs, post-processing profiles or physical-device visual profiling are complete.
