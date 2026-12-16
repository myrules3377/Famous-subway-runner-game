using UnityEngine;
namespace SubwayNexus.Graphics
{
    [DisallowMultipleComponent]
    public sealed class SurfaceMaterialController : MonoBehaviour
    {
        [SerializeField] private Renderer targetRenderer;
        [SerializeField] private Color tint = Color.white;
        [SerializeField, Range(0f, 1f)] private float emissionStrength;
        [SerializeField] private string colorProperty = "_BaseColor";
        [SerializeField] private string emissionProperty = "_EmissionColor";
        private MaterialPropertyBlock block;
        private int colorId, emissionId;
        private void Awake()
        {
            if (targetRenderer == null) targetRenderer = GetComponent<Renderer>();
            block = new MaterialPropertyBlock();
            colorId = Shader.PropertyToID(string.IsNullOrWhiteSpace(colorProperty) ? "_BaseColor" : colorProperty);
            emissionId = Shader.PropertyToID(string.IsNullOrWhiteSpace(emissionProperty) ? "_EmissionColor" : emissionProperty);
            Apply();
        }
        public void SetTint(Color value) { tint = value; Apply(); }
        public void SetEmission(float value) { emissionStrength = Mathf.Clamp01(value); Apply(); }
        private void Apply()
        {
            if (targetRenderer == null || block == null) return;
            targetRenderer.GetPropertyBlock(block);
            block.SetColor(colorId, tint);
            block.SetColor(emissionId, tint * emissionStrength);
            targetRenderer.SetPropertyBlock(block);
        }
    }
}