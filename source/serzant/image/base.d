module serzant.image.base;

import serzant.image;
import jitkernel;
import bindbc.opengl;
import std.string;
import std.uni;
import std.file;
import std.path;

public class Image {
	enum ChannelData {
		UInt8,
		UInt16,
		UInt32,
		UInt64,
		Float8,
		Float16,
		Float32,
		Float64,
	}

	public Texture texture;
	public bool hdr;
	public ChannelData channelData;
	public @property Vector2 resolution () { return texture.size; }
	public @property Vector2 resolution (Vector2 data) { return texture.size = data; }

	alias texture this;

	public void upload (GLenum type, const (void)* data, int w, int h) {
		texture.use();
		glBindTexture(GL_TEXTURE_2D, texture.id);
		glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
		glTexSubImage2D(
			GL_TEXTURE_2D,
			0,
			0,
			0,
			cast (int) (resolution.x.raw),
			cast (int) (resolution.y.raw),
			GL_RGBA,
			type,
			data,
		);
		glBindTexture(GL_TEXTURE_2D, 0);
	}
	
	this () {}
	this (string path) {
		string norm = path.toLower();
		if (
			norm.endsWith(".png")
			|| norm.endsWith(".jpg")
		) {
			loadImageSTB(path, this);
		}
	}
}
