module image.stb;

import image;

import jitkernel;
import bindbc.opengl;
import std.stdio;
import std.string;

// C declarations
extern (C) {
	void* stbi_load(const char* filename, int* x, int* y, int* channels, int desired);
	ushort* stbi_load_16(const char* filename, int* x, int* y, int* channels, int desired);
	float* stbi_loadf(const char* filename, int* x, int* y, int* channels, int desired);
	int stbi_is_16_bit(const char* filename);
	int stbi_is_hdr(const char* filename);
	void stbi_image_free(void* data);
	void stbi_set_flip_vertically_on_load(int flip);
}

public void loadImageSTB (Image image, string path) {
	stbi_set_flip_vertically_on_load(1);
	int w, h, comp;
	auto cpath = path.toStringz;

	image.hdr = cast(bool) stbi_is_hdr(cpath);
	image.channelData = Image.ChannelData.UInt8;
	if (stbi_is_16_bit(cpath)) image.channelData = Image.ChannelData.UInt16;

	void* data;
	GLenum inputType;

	if (image.hdr) {
		image.channelData = Image.ChannelData.Float32;
		data = stbi_loadf(cpath, &w, &h, &comp, 4);
		inputType = GL_FLOAT;
	} else if (image.channelData == Image.ChannelData.UInt16) {
		data = stbi_load_16(cpath, &w, &h, &comp, 4);
		inputType = GL_UNSIGNED_SHORT;
	} else {
		data = stbi_load(path.toStringz, &w, &h, &comp, 4);
		inputType = GL_UNSIGNED_BYTE;
	}

	if (data is null)
		throw new Exception("Failed to load image: " ~ path);

	image.texture = new Texture(Vector2(Radian(w), Radian(h)));
	image.upload(inputType, data, w, h);

	stbi_image_free(data);
	writeln("Loaded PNG:");
	writeln(w, h);
	writeln(image.hdr);
	writeln(image.channelData);
	writeln(inputType);
	writeln(image.texture.id);
}
