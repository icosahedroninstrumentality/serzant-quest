/// This shape follows the IcoShapes model
module shape.blob;

import jitkernel;

public T calculateShapeBlob (T, K) (K k, T sample, T center, T radius, T corner) {
	return k.pow(k.abs(sample - center) / radius, (radius * Radian(2)) / corner);
}

public Radian calculateShapeBlobSolution (T, K) (K k, T center, T radius, T corner, T sample, string dimension) {
	static assert(
		is(T == Vector2) || is(T == Vector3) || is(T == Vector4),
		"calculateShapeBlobSolution requires T to be Vector2, Vector3 or Vector4"
	);

	enum dimensions = is(T == Vector2) ? 2 : is(T == Vector3) ? 3 : 4;

	size_t dim;
	switch (dimension) {
		case "x": dim = 0; break;
		case "y": dim = 1; break;
		case "z": dim = 2; break;
		case "w": dim = 3; break;
		default: assert(false, "Unknown dimension: " ~ dimension);
	}

	Radian sumOthers = Radian(0);
	foreach (i; 0 .. dimensions) {
		if (i == dim)
			continue;
		Radian sampleI = sample[i];
		Radian centerI = center[i];
		Radian radiusI = radius[i];
		Radian cornerI = corner[i];
		sumOthers += k.pow(k.abs(sampleI - centerI) / radiusI, (radiusI * Radian(2)) / cornerI);
	}

	Radian remaining = Radian(1) - sumOthers;
	Radian radiusDim = radius[dim];
	Radian cornerDim = corner[dim];
	Radian offset = radiusDim * k.pow(remaining, cornerDim / (radiusDim * Radian(2)));

	return center[dim] + offset;
}
