import std.stdio;

import serzant;

void main () {
	Window.load();
	Resource.load();

	while (Window.running) {
		Window.poll();
		Texture.clearRaw(Vector4.zero);
		Resource.moaiAngry.texture.copyTo(
			Texture.raw,
			Resource.moaiAngry.rect,
			Vector4(
				Window.cursor.x,
				Window.cursor.y,
				Radian(200),
				Radian(300),
			)
		);
		Window.swap();
	}
}
