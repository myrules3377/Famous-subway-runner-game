using UnityEngine;
namespace SubwayNexus.Graphics
{
    [DisallowMultipleComponent]
    public sealed class SurfaceMaterialController : MonoBehaviour
    {
        [SerializeField] private Renderer targetRenderer;
        [SerializeField] private Color tint = Color.white;
        [SerializeField, Range(0f, 1f)] private float emissionStrength;
        [SerializeField, Range(0f, 1f)] private float metallic = 0.5f;
        [SerializeField, Range(0f, 1f)] private float smoothness = 0.7f;
        [SerializeField, Range(0f, 1f)] private float wetness;
        [SerializeField] private string colorProperty = "_BaseColor";
        [SerializeField] private string emissionProperty = "_EmissionColor";
        private MaterialPropertyBlock block;
        private int colorId, emissionId, metallicId, smoothnessId;
        private void Awake()
        {
            if (targetRenderer == null) targetRenderer = GetComponent<Renderer>();
            block = new MaterialPropertyBlock();
            colorId = Shader.PropertyToID(string.IsNullOrWhiteSpace(colorProperty) ? "_BaseColor" : colorProperty);
            emissionId = Shader.PropertyToID(string.IsNullOrWhiteSpace(emissionProperty) ? "_EmissionColor" : emissionProperty);
            metallicId = Shader.PropertyToID("_Metallic");
            smoothnessId = Shader.PropertyToID("_Smoothness");
            Apply();
        }
        public void SetTint(Color value) { tint = value; Apply(); }
        public void SetEmission(float value) { emissionStrength = Mathf.Clamp01(value); Apply(); }
        public void SetWetness(float value) { wetness = Mathf.Clamp01(value); Apply(); }
        public void SetPbr(float metallicValue, float smoothnessValue)
        {
            metallic = Mathf.Clamp01(metallicValue);
            smoothness = Mathf.Clamp01(smoothnessValue);
            Apply();
        }
        private void Apply()
        {
            if (targetRenderer == null || block == null) return;
            targetRenderer.GetPropertyBlock(block);
            block.SetColor(colorId, tint);
            block.SetColor(emissionId, tint * emissionStrength);
            block.SetFloat(metallicId, Mathf.Lerp(metallic, 1f, wetness * 0.35f));
            block.SetFloat(smoothnessId, Mathf.Lerp(smoothness, 1f, wetness));
            targetRenderer.SetPropertyBlock(block);
        }
    }
}