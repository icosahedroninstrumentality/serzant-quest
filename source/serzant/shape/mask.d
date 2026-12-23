/// This shape follows the IcoShapes model
module shape.mask;

import jitkernel;

public T calculateShapeMask (T, K) (
	K k, T distance, T aliasFactor
) {
	return k.max(Radian(0), Radian(1) - k.pow(distance, aliasFactor));
}
