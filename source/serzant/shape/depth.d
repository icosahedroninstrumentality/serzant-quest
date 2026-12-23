/// This shape follows the IcoShapes model
module shape.depth;

import jitkernel;
import std.math;

public T calculateShapeDepth (T, K) (
	K k = std.math, T distance,
) {
	return 1 - distance;
}
