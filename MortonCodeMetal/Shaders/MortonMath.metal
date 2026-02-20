inline float safe_normalize(float value, float min_value, float max_value) {
    float range = max(max_value - min_value, 1e-20f);
    return clamp((value - min_value) / range, 0.0f, 1.0f);
}

inline uint max_quantized_value(uint bits_per_axis) {
    if (bits_per_axis >= 32u) {
        return 0xffffffffu;
    }

    return (1u << bits_per_axis) - 1u;
}

inline uint quantize(float value, float min_value, float max_value, uint max_value_int) {
    float normalized = safe_normalize(value, min_value, max_value);
    return uint(rint(normalized * float(max_value_int)));
}
