module serzant.resource;

import serzant;

public abstract class Resource {
	private __gshared immutable ubyte[] moaiAngry_ =
	cast(immutable ubyte[]) import("pexels-anthony-s-images-407277901-14945247.jpg");
	public __gshared Image moaiAngry;
	
	static void load () {
		moaiAngry = loadImageSTB(moaiAngry_);
	}
}
