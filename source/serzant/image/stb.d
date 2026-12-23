module serzant.image.stb;

import serzant.image;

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
	void* stbi_load_from_memory(const ubyte* buffer, int len, int* x, int* y, int* channels, int desired);
	ushort* stbi_load_16_from_memory(const ubyte* buffer, int len, int* x, int* y, int* channels, int desired);
	float* stbi_loadf_from_memory(const ubyte* buffer, int len, int* x, int* y, int* channels, int desired);
	int stbi_is_16_bit_from_memory(const ubyte* buffer, int len);
	int stbi_is_hdr_from_memory(const ubyte* buffer, int len);
}

public Image loadImageSTB (string path, Image image = new Image()) {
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

	return image;
}

public Image loadImageSTB (const(ubyte)[] data, Image image = new Image()) {
	stbi_set_flip_vertically_on_load(1);
	int w, h, comp;

	auto ptr = cast(const ubyte*) data.ptr;
	auto len = cast(int) data.length;

	image.hdr = cast(bool) stbi_is_hdr_from_memory(ptr, len);
	image.channelData = Image.ChannelData.UInt8;
	if (stbi_is_16_bit_from_memory(ptr, len)) image.channelData = Image.ChannelData.UInt16;

	void* pixels;
	GLenum inputType;

	if (image.hdr) {
		image.channelData = Image.ChannelData.Float32;
		pixels = stbi_loadf_from_memory(ptr, len, &w, &h, &comp, 4);
		inputType = GL_FLOAT;
	} else if (image.channelData == Image.ChannelData.UInt16) {
		pixels = stbi_load_16_from_memory(ptr, len, &w, &h, &comp, 4);
		inputType = GL_UNSIGNED_SHORT;
	} else {
		pixels = stbi_load_from_memory(ptr, len, &w, &h, &comp, 4);
		inputType = GL_UNSIGNED_BYTE;
	}

	if (pixels is null)
		throw new Exception("Failed to load image from memory.");

	image.texture = new Texture(Vector2(Radian(w), Radian(h)));
	image.upload(inputType, pixels, w, h);

	stbi_image_free(pixels);
	writeln("Loaded from memory.");
	writeln(w, h);
	writeln(image.hdr);
	writeln(image.channelData);
	writeln(inputType);
	writeln(image.texture.id);

	return image;
}
