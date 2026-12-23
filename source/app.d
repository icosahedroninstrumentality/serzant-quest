import std.stdio;
import serzant.window;

void main () {
	Window.load();

	while (Window.running) {
		Window.poll();
		Texture.clearRaw(Vector4.zero);
		Window.swap();
	}
}
