# Phase 03 — Next-Generation Graphics

## Integrated runtime systems
- GraphicsQualityController: low/medium/high runtime tiers, frame-rate target, shadow distance/resolution, LOD bias, anti-aliasing policy and conservative adaptive sampling. The low tier targets 30 FPS; higher tiers target the configured 60 FPS where supported.
- EnvironmentLightingController: normalized day cycle, directional light color/intensity, ambient tint and exponential fog.
- SurfaceMaterialController: per-renderer tint/emission, metallic, smoothness and wet-surface response through MaterialPropertyBlock, avoiding per-renderer material instances.
- NeonPulse.shader: lightweight URP forward shader with animated emission and a Fresnel rim for cyan rail accents and station lighting.
- RunnerVisualEffects: running dust, jump burst, slide sparks, rail sparks and impact burst hooks.
- GraphicsGameplayBridge: connects runner movement events to particles and camera feedback.
- CameraMotionEffects: smooth speed-based FOV and decaying impact kick.
- Global URP post-processing: restrained bloom, vignette and color adjustments.

## Generated scene integration
**Subway Nexus > Setup > Initialize Complete Project** creates and activates a persistent URP pipeline asset, clears per-quality pipeline overrides so every tier inherits URP, creates the playable Runner scene and connects the graphics systems. The scene includes a representative metallic metro train, dark glass windows, station columns, illuminated trim, three rail strips, reusable PBR material assets, an animated day/night light cycle, a global Volume Profile, camera post-processing support, low-overdraw particle systems and a restrained wet-metal track finish and animated cyan/gold emissive shader accents.

## Mobile performance policy
- Prefer a stable 60 FPS target where device capability allows; adaptive low tier targets 30 FPS.
- Prefer shared materials, MaterialPropertyBlock, baked lighting, LODs, occlusion culling and GPU instancing.
- Keep bloom restrained and avoid full-screen transparent layers, expensive realtime reflections and excessive shadow-casting lights.
- Adaptive quality changes only after repeated FPS samples to avoid rapid oscillation.
- Profile on representative low-, mid- and high-tier Android hardware before choosing release defaults.

## Verification checklist
1. Open with Unity 6.0.58f1 and allow URP packages to resolve.
2. Run the complete project setup and inspect generated material/profile assets.
3. Compile runtime and editor assemblies.
4. Verify lighting, fog, global Volume, PBR materials and post-processing in Game view.
5. Trigger jump, slide, rail grind and obstacle impact to verify particles and camera response.
6. Profile low, medium and high tiers on target Android hardware and confirm readable visuals and stable frame pacing.

## Remaining production-art boundary
The generated scene and assets provide a connected graphics foundation and representative visual pass. Advanced multi-pass Shader Graph materials, detailed production train/station meshes, authored texture sets, final character art, final environment lighting per city and physical-device visual profiling remain part of the later art/world production work. They must not be claimed as complete by this phase's source checks alone.
