inline uint morton_code_2d(uint x, uint y, uint bits_per_axis) {
    uint code = 0;

    for (uint bit = 0; bit < bits_per_axis; ++bit) {
        code |= (((x >> bit) & 1u) << (2u * bit));
        code |= (((y >> bit) & 1u) << (2u * bit + 1u));
    }

    return code;
}

inline uint morton_code_3d(uint x, uint y, uint z, uint bits_per_axis) {
    uint code = 0;

    for (uint bit = 0; bit < bits_per_axis; ++bit) {
        code |= (((x >> bit) & 1u) << (3u * bit));
        code |= (((y >> bit) & 1u) << (3u * bit + 1u));
        code |= (((z >> bit) & 1u) << (3u * bit + 2u));
    }

    return code;
}
