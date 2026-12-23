module serzant.window;

import bindbc.opengl;
import glfw3.api;
import std.string;
import std.conv;
import std.stdio;
import core.time;
public import jitkernel;
import core.thread;

public static class Window {
	static extern(C) void keyCallback(GLFWwindow* window, int key, int scancode, int action, int mods) nothrow @nogc {} 
	
	static void load () {
		glfwInit();
		
		glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 3);
		glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 3);
		glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE);
		version(OSX) glfwWindowHint(GLFW_OPENGL_FORWARD_COMPAT, GLFW_TRUE);
		
		glfwWindowHint(GLFW_RED_BITS, 16);
		glfwWindowHint(GLFW_GREEN_BITS, 16);
		glfwWindowHint(GLFW_BLUE_BITS, 16);
		glfwWindowHint(GLFW_ALPHA_BITS, 16);
		glfwWindowHint(GLFW_SRGB_CAPABLE, GLFW_TRUE);

		handle = glfwCreateWindow(1920, 1080, "Serzant Quest".toStringz, null, null);
		glfwMakeContextCurrent(handle);
		glfwSwapInterval(1); // Enable VSync
		
		GLSupport glstatus = loadOpenGL();
		if (glstatus == GLSupport.badLibrary || glstatus == GLSupport.noLibrary)
			throw new Error("Couldn't load any compatible version of OpenGL!");
		if (glstatus == GLSupport.noContext) throw new Error("Missing OpenGL context!");

		string[] extensions = glGetString(GL_EXTENSIONS).to!string.split;
		bool supportedExtension (string extension) {
			return extensions.canFind(extension);
		}
		Texture.floatRenderable = supportedExtension("GL_EXT_color_buffer_float");
		Texture.internalFormat = Texture.floatRenderable ? GL_RGBA16F : GL_RGBA8;
		Texture.pixelType = Texture.floatRenderable ? GL_HALF_FLOAT : GL_UNSIGNED_BYTE;

		glGenFramebuffers(1, &fb);
		glfwSetKeyCallback(handle, &keyCallback);
	}

	__gshared GLFWwindow* handle;
	__gshared Vector2 size;
	__gshared Vector2 cursor;

	static @property running () {
		return !glfwWindowShouldClose(handle);
	}

	static void poll () {
		Thread.sleep((1000/60).msecs);
		glfwPollEvents();
		int w, h;
		double x, y;
		glfwGetFramebufferSize(handle, &w, &h);
		glfwGetCursorPos(handle, &x, &y);
		y = h - y;
		size.x = Radian(w);
		size.y = Radian(h);
		glViewport(0, 0, w, h);
		cursor.x = Radian(x);
		cursor.y = Radian(y);
		if (Texture.screen is null || Texture.screen.size != size) {
			Texture.screen = new Texture(size);
			Texture.temp = new Texture(size);
		}
	}

	static void swap () {
		glfwSwapBuffers(handle);
	}
}
