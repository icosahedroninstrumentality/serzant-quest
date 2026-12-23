module material.glass;

import jitkernel;
import shape;
import shape.depth;

public struct Glass {
	public Vector2 position;
	public Vector2 radius;
	public Vector2 corner;
	public Texture backface;

	public void draw (Texture target) {
		Vector4 area = Vector4(
			position.x - radius.x,
			position.y - radius.y,
			radius.x * Radian(2),
			radius.y * Radian(2),
		);
		k.draw(target, area, this);
	}

	private __gshared Kernel!Glass k;

	shared static this () {
		k = new Kernel!Glass((Kernel!Glass k, ref Vector4 area, ref Glass data) {
			Radian aliasFactor_;
			Vector2 pixel_;
			k.prehook((Kernel!Glass k, ref Vector4 area, ref Glass data) {
				aliasFactor_ = Radian(.25) * min(data.radius.x, data.radius.y);
				pixel_ = Vector2.one / data.backface.size;
			});
			auto backface = k.link(data.backface);
			auto pixel = k.link(pixel_);
			auto position = k.link(data.position);
			auto radius = k.link(data.radius);
			auto corner = k.link(data.corner);
			auto aliasFactor = k.link(aliasFactor_);
			auto uv = k.uv.component!"xy";

			auto _dx = calculateShapeBlob(k, k.coord.component!"xy" + Vector2(Radian(1), Radian(0)), position, radius, corner);
			auto _dy = calculateShapeBlob(k, k.coord.component!"xy" + Vector2(Radian(0), Radian(1)), position, radius, corner);
			auto _dz = calculateShapeBlob(k, k.coord.component!"xy", position, radius, corner);
			auto distance = k.compose(
				_dx.component!"x" + _dx.component!"y",
				_dy.component!"x" + _dy.component!"y",
				_dz.component!"x" + _dz.component!"y",
			);
			auto mask = calculateShapeMask(k, distance.component!"z", aliasFactor);
			auto curvature = k.pow(distance.component!"z", Radian(2));
			auto depth = k.one - curvature;
			auto grad = k.compose(distance.component!"x" - distance.component!"z", distance.component!"y" - distance.component!"z");
			auto direction = k.normalize(grad + k.epsilon);
			auto offsetRefraction = direction * curvature * corner * pixel * k.two;
			auto offsetReflection = direction * depth * corner * pixel * k.two;

			auto abberation = Radian(.92);

			auto refracted = k.compose(
				k.sample(backface, uv - offsetRefraction).component!"r",
				k.sample(backface, uv - offsetRefraction * abberation).component!"g",
				k.sample(backface, uv - offsetRefraction * abberation * abberation).component!"b",
				Radian.one,
			);
	
			auto reflected = k.compose(
				k.sample(backface, uv + offsetReflection).component!"r",
				k.sample(backface, uv + offsetReflection * abberation).component!"g",
				k.sample(backface, uv + offsetReflection * abberation * abberation).component!"b",
				Radian.one,
			);

			auto background = k.sample(backface, uv);

			auto rimSize = k.literal(Radian(2));
			auto streak = k.pow(k.abs(k.dot(direction, Degree(45).direction)), k.two);
			auto rS = calculateShapeBlob(
				k, k.coord.component!"xy",
				position,
				k.max(radius - rimSize, Vector2.zero),
				k.max(corner - rimSize, Vector2.zero),
			);
			auto rim = mask - calculateShapeMask(k, rS.component!"x"+rS.component!"y", aliasFactor);

			k.output(
				k.mix(
					background,
					k.mix(
						k.mix(refracted * depth, reflected, curvature),
						Vector4.one * k.abs(streak),
						//k.pow(distance.component!"z", aliasFactor * Radian(.25))
						rim
					),
					mask
				)
			);
		});
	}
}

